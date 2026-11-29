CREATE DATABASE airflow;
CREATE DATABASE ecommerce_llm;

-- Enable pgvector extension and create schemas on all databases

-- postgres database
CREATE EXTENSION IF NOT EXISTS vector;
CREATE SCHEMA IF NOT EXISTS postgres;

\c airflow
CREATE EXTENSION IF NOT EXISTS vector;
CREATE SCHEMA IF NOT EXISTS airflow;

\c ecommerce_llm
CREATE EXTENSION IF NOT EXISTS vector;
CREATE SCHEMA IF NOT EXISTS ecommerce_llm;
