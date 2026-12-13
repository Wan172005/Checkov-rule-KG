"""
Utility module for accessing language models consistently across the project.
Provides pre-configured LLM instances ready to use.
"""
import os
from pathlib import Path
from dotenv import load_dotenv
from langchain_openai import AzureChatOpenAI
from .paths import ENV_FILE

# Load environment variables from .env file if it exists
load_dotenv(dotenv_path=ENV_FILE)

# Pre-configured model instances
azure_gpt_4o_mini = AzureChatOpenAI(
    azure_deployment="gpt-4o-mini",
    api_version="2024-12-01-preview",
    temperature=0.0,
)

# You can add more models here as needed
azure_gpt_4o = AzureChatOpenAI(
    azure_deployment="gpt-4o",
    api_version="2024-12-01-preview",
    temperature=0.0,
)

def get_model(model_name):
    """
    Get a pre-configured model instance based on the model name.

    Args:
        model_name (str): Name of the model to retrieve.

    Returns:
        Model instance.
    """
    if model_name == "azure_gpt_4o_mini":
        return azure_gpt_4o_mini
    elif model_name == "azure_gpt_4o":
        return azure_gpt_4o
    else:
        raise ValueError(f"Model '{model_name}' is not recognized.")