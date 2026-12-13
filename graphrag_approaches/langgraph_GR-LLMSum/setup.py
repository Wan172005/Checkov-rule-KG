from setuptools import setup, find_packages

setup(
    name="terraform-agent",
    version="0.1.0",
    packages=find_packages(),
    install_requires=[
        "langchain-openai",
        "langgraph",
        "neo4j",
        "langchain_chroma",
        "langchain_huggingface"
    ],
)