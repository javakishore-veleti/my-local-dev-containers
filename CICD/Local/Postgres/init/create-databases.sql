CREATE DATABASE airflow;
CREATE DATABASE ecommerce_llm;

-- Enable pgvector extension on all databases
CREATE EXTENSION IF NOT EXISTS vector;

\c airflow
CREATE EXTENSION IF NOT EXISTS vector;

\c ecommerce_llm
CREATE EXTENSION IF NOT EXISTS vector;
