import os
from typing import List, Dict
import logging

from langchain.text_splitter import MarkdownTextSplitter
from langchain_chroma import Chroma
from langchain_huggingface import HuggingFaceEmbeddings
from langchain.schema import Document
from langchain.text_splitter import RecursiveCharacterTextSplitter
import re


class NaiveRAG:
    """A simple naive RAG implementation for Terraform docs."""

    def __init__(self,
                 docs_dir: str,
                 embedding_model: str = "all-mpnet-base-v2",
                 persist_directory: str = "./naive_chroma_db"):
        """
        Initialize the naive RAG system.

        Args:
            docs_dir: Directory containing markdown documentation files
            embedding_model: HuggingFace model name for embeddings
            persist_directory: Directory to store the vector database
        """
        self.docs_dir = docs_dir

        module_dir = os.path.dirname(os.path.abspath(__file__))
        self.persist_directory = os.path.join(module_dir, persist_directory)

        # Initialize embedding model
        self.embeddings = HuggingFaceEmbeddings(model_name=embedding_model)

        # Load and process documents if vector store doesn't exist
        if not os.path.exists(self.persist_directory):
            docs = self._load_documents()
            chunks = self._chunk_documents(docs)

            # Create new vector store
            self.vector_store = Chroma.from_documents(
                documents=chunks,
                embedding=self.embeddings,
                persist_directory=self.persist_directory
            )
        else:
            # Load existing vector store
            self.vector_store = Chroma(
                persist_directory=self.persist_directory,
                embedding_function=self.embeddings
            )

    def _load_documents(self) -> List[Document]:
        """Load all markdown files from the docs directory."""
        documents = []

        for filename in os.listdir(self.docs_dir):
            if filename.endswith('.md'):
                file_path = os.path.join(self.docs_dir, filename)
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        content = f.read()

                    # Create LangChain document
                    doc = Document(
                        page_content=content,
                        metadata={"source": filename}
                    )
                    documents.append(doc)
                except Exception as e:
                    logging.error(f"Error loading {filename}: {str(e)}")

        logging.info(f"Loaded {len(documents)} documents")
        return documents

    def _chunk_documents(self, documents, chunk_size=1500, chunk_overlap=150):
        """Simple baseline chunking function for Terraform documentation.

        Args:
            documents: List of documents, each containing content and metadata with at least a "source" field
            chunk_size: Size of chunks in characters (default: 700)
            chunk_overlap: Overlap between chunks in characters (default: 100)

        Returns:
            List of chunks with metadata
        """
        from langchain.text_splitter import RecursiveCharacterTextSplitter
        import re

        # Initialize the text splitter with section-aware separators
        text_splitter = RecursiveCharacterTextSplitter(
            chunk_size=chunk_size,
            chunk_overlap=chunk_overlap,
            separators=["\n## ", "\n### ", "\n\n", "\n", ". ", " ", ""]
        )

        all_chunks = []

        for doc in documents:
            content = doc.page_content if hasattr(doc, 'page_content') else doc['content']
            metadata = doc.metadata if hasattr(doc, 'metadata') else doc.get('metadata', {})
            source = metadata.get('source', 'unknown')

            # Try to extract resource type from content or filename
            resource_type = None
            resource_match = re.search(r'# Resource: (aws_[^\n]+)', content)
            if resource_match:
                resource_type = resource_match.group(1).strip()
            else:
                filename_match = re.search(r'(aws_[a-z0-9_]+)', source)
                if filename_match:
                    resource_type = filename_match.group(1)

            # Create chunks of the original content
            chunks = text_splitter.create_documents([content])

            # Add metadata and prepend resource type to each chunk
            for i, chunk in enumerate(chunks):
                if resource_type:
                    # Add resource type to the beginning of each chunk
                    if not chunk.page_content.startswith(f"Resource: {resource_type}"):
                        chunk.page_content = f"Resource: {resource_type}\n\n{chunk.page_content}"

                    # Add to metadata as well
                    chunk.metadata = {
                        "source": source,
                        "chunk_index": i,
                        "total_chunks": len(chunks),
                        "resource_type": resource_type
                    }
                else:
                    chunk.metadata = {
                        "source": source,
                        "chunk_index": i,
                        "total_chunks": len(chunks)
                    }

            all_chunks.extend(chunks)
        logging.info(f"Created {len(all_chunks)} chunks")
        return all_chunks

    def query(self, query_text: str, k: int = 5) -> List[Dict]:
        """
        Query the RAG system.

        Args:
            query_text: The query text
            k: Number of results to return

        Returns:
            List of retrieved documents with similarity scores
        """
        # Simple similarity search
        docs_and_scores = self.vector_store.similarity_search_with_score(
            query=query_text,
            k=k
        )

        # Format results
        results = []
        for doc, score in docs_and_scores:
            results.append({
                "content": doc.page_content,
                "metadata": doc.metadata,
                "score": score
            })

        return results

    def generate(self, query_text: str, llm, k: int = 5):
        """
        Generate a response using the retrieved documents.

        Args:
            query_text: The query text
            llm: Language model instance (from LangChain)
            k: Number of documents to retrieve

        Returns:
            Generated response
        """
        # Retrieve relevant documents
        retrieved_docs = self.query(query_text, k)

        # Construct prompt with retrieved content
        context = "\n\n".join([doc["content"] for doc in retrieved_docs])
        #print(context)

        system_message = """
                    You are TerraformAI, an AI agent that builds and deploys Cloud Infrastructure written in Terraform HCL. 
                    Generate a description of the Terraform program you will define, followed by a single Terraform HCL program in response to each of my Instructions. 
                    Make sure the configuration is deployable. Create IAM roles as needed. If variables are used, make sure default values are supplied. 
                    Be sure to include a valid provider configuration within a valid region. 
                    Make sure there are no undeclared resources (e.g., as references) or variables, that is, all resources and variables needed in the configuration should be fully specified. 
                    """

        prompt = f"""Here is some additional knowledge/context retrieved from Terraform
                documentation, that may (or may not) potentially help you answer the question:
                
                DOCUMENTATION:
                {context}
                
                USER QUERY: {query_text}
                
                Generate the appropriate Terraform code to address the query.
                """

        messages = [
            {"role": "system", "content": system_message},
            {"role": "user", "content": prompt}
        ]

        # Generate response
        response = llm.invoke(messages)

        return response