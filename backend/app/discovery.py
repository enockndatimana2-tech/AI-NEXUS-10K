"""Curated, review-first discovery catalog.

This module intentionally performs no network crawling. Candidates are sourced
from a maintained catalog and remain unverified/listed until an administrator
reviews and imports them. This avoids SSRF and accidental activation.
"""
from dataclasses import dataclass, asdict


@dataclass(frozen=True)
class Candidate:
    id: str
    name: str
    provider: str
    category: str
    description: str
    docs_url: str
    capabilities: tuple[str, ...]
    verification: str = "unverified"
    status: str = "listed"


CATALOG = (
    Candidate("openai-api", "OpenAI API", "OpenAI", "llm", "API platform for language, multimodal, and tool-using models.", "https://platform.openai.com/docs", ("chat", "embeddings", "tools", "multimodal")),
    Candidate("anthropic-api", "Anthropic API", "Anthropic", "llm", "API platform for Claude models and tool use.", "https://docs.anthropic.com/", ("chat", "tools", "long-context")),
    Candidate("google-ai", "Google AI Developer API", "Google", "llm", "Developer API for Gemini models.", "https://ai.google.dev/gemini-api/docs", ("chat", "multimodal", "embeddings")),
    Candidate("huggingface-hub", "Hugging Face Hub", "Hugging Face", "model-platform", "Model and dataset discovery with hosted inference options.", "https://huggingface.co/docs", ("model-discovery", "inference", "datasets")),
    Candidate("ollama", "Ollama", "Ollama", "local-models", "Local model runtime with an HTTP API.", "https://github.com/ollama/ollama/blob/main/docs/api.md", ("local-inference", "model-management")),
    Candidate("mistral-api", "Mistral API", "Mistral AI", "llm", "API access to Mistral language models.", "https://docs.mistral.ai/", ("chat", "embeddings", "tools")),
    Candidate("cohere-api", "Cohere API", "Cohere", "llm", "Language and retrieval APIs for enterprise applications.", "https://docs.cohere.com/", ("chat", "embeddings", "rerank")),
    Candidate("pinecone", "Pinecone", "Pinecone", "vector-database", "Managed vector database for semantic search and retrieval.", "https://docs.pinecone.io/", ("vector-search", "retrieval")),
    Candidate("qdrant", "Qdrant", "Qdrant", "vector-database", "Vector database with filtering and similarity search.", "https://qdrant.tech/documentation/", ("vector-search", "retrieval", "filtering")),
    Candidate("weaviate", "Weaviate", "Weaviate", "vector-database", "Vector database for semantic and hybrid search.", "https://weaviate.io/developers/weaviate", ("vector-search", "hybrid-search")),
    Candidate("langchain", "LangChain", "LangChain", "orchestration", "Frameworks for composing LLM applications and agents.", "https://python.langchain.com/docs/", ("orchestration", "agents", "retrieval")),
    Candidate("model-context-protocol", "Model Context Protocol", "MCP", "protocol", "Open protocol for connecting AI applications to tools and context.", "https://modelcontextprotocol.io/docs", ("tool-protocol", "context", "interoperability")),
)


def discover_candidates(query: str | None = None, category: str | None = None) -> list[dict]:
    """Return matching catalog candidates; never claims a live connection."""
    needle = (query or "").strip().casefold()
    wanted_category = (category or "").strip().casefold()
    results = []
    for candidate in CATALOG:
        item = asdict(candidate)
        item["capabilities"] = list(candidate.capabilities)
        searchable = " ".join((candidate.name, candidate.provider, candidate.description, *candidate.capabilities)).casefold()
        if needle and needle not in searchable:
            continue
        if wanted_category and candidate.category.casefold() != wanted_category:
            continue
        results.append(item)
    return results
