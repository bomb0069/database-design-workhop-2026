# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

A hands-on workshop for learning database design. Labs progress from simple relational design (single table in PostgreSQL) through increasingly complex schemas, then introduce alternative database technologies (graph DB, document DB, object DB, time series DB).

## Structure

- Each lab lives in its own folder: `labXX-topic-name/`
- Each lab uses `docker-compose` to run the required database tools
- Labs are numbered sequentially and should be completed in order

## Lab Progression

1. Start with simple single-table design in PostgreSQL
2. Gradually increase complexity (relations, normalization, indexing, etc.)
3. Once relational design is solid, introduce other database technologies (graph, document, object, time series)

## Conventions

- Lab folders follow the pattern `labXX-topic-name` (e.g., `lab01-single-table`)
- Each lab is self-contained with its own `docker-compose.yml`
- Target audience is beginner database designers
