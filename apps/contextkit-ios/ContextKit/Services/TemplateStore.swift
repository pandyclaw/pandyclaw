import SwiftUI

@Observable
class TemplateStore {
    var templates: [LanguageTemplate] = []

    init() {
        loadTemplates()
    }

    private func loadTemplates() {
        guard let url = Bundle.main.url(forResource: "SampleTemplates", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([LanguageTemplate].self, from: data) else {
            templates = Self.fallbackTemplates
            return
        }
        templates = decoded
    }

    static let fallbackTemplates: [LanguageTemplate] = [
        LanguageTemplate(
            id: "react",
            name: "React / Next.js",
            language: "TypeScript",
            icon: "atom",
            filePatterns: ["src/**/*.tsx", "src/**/*.ts", "app/**/*.tsx", "components/**/*.tsx"],
            defaultStrategy: "smart-pack",
            sampleConfig: """
            {
              "name": "react-nextjs",
              "strategy": "smart-pack",
              "include": [
                "src/**/*.tsx",
                "src/**/*.ts",
                "app/**/*.tsx",
                "components/**/*.tsx"
              ],
              "exclude": [
                "node_modules",
                "**/*.test.tsx",
                "**/*.spec.ts",
                ".next"
              ],
              "priority": [
                "app/layout.tsx",
                "app/page.tsx",
                "src/lib/**"
              ],
              "tokenBudget": 128000
            }
            """,
            sampleCode: """
            // app/page.tsx
            import { Suspense } from 'react'
            import { Dashboard } from '@/components/Dashboard'
            import { fetchMetrics } from '@/lib/api'

            export default async function Home() {
              const metrics = await fetchMetrics()
              return (
                <main className="min-h-screen p-8">
                  <h1 className="text-3xl font-bold mb-6">Dashboard</h1>
                  <Suspense fallback={<div>Loading...</div>}>
                    <Dashboard data={metrics} />
                  </Suspense>
                </main>
              )
            }
            """
        ),
        LanguageTemplate(
            id: "python",
            name: "Python / FastAPI",
            language: "Python",
            icon: "chevron.left.forwardslash.chevron.right",
            filePatterns: ["**/*.py", "pyproject.toml", "requirements.txt"],
            defaultStrategy: "smart-pack",
            sampleConfig: """
            {
              "name": "python-fastapi",
              "strategy": "smart-pack",
              "include": [
                "app/**/*.py",
                "src/**/*.py",
                "pyproject.toml"
              ],
              "exclude": [
                "__pycache__",
                "*.pyc",
                ".venv",
                "tests/**"
              ],
              "priority": [
                "app/main.py",
                "app/models/**",
                "app/routers/**"
              ],
              "tokenBudget": 100000
            }
            """,
            sampleCode: """
            # app/main.py
            from fastapi import FastAPI
            from app.routers import users, items
            from app.db import engine, Base

            app = FastAPI(title="My API", version="1.0.0")

            Base.metadata.create_all(bind=engine)

            app.include_router(users.router, prefix="/users", tags=["users"])
            app.include_router(items.router, prefix="/items", tags=["items"])

            @app.get("/health")
            async def health_check():
                return {"status": "healthy"}
            """
        ),
        LanguageTemplate(
            id: "node",
            name: "Node.js / Express",
            language: "JavaScript",
            icon: "server.rack",
            filePatterns: ["src/**/*.js", "src/**/*.ts", "routes/**/*.js", "package.json"],
            defaultStrategy: "summary",
            sampleConfig: """
            {
              "name": "node-express",
              "strategy": "summary",
              "include": [
                "src/**/*.js",
                "src/**/*.ts",
                "routes/**/*.js",
                "package.json"
              ],
              "exclude": [
                "node_modules",
                "dist",
                "**/*.test.js",
                "coverage"
              ],
              "priority": [
                "src/app.js",
                "src/server.js",
                "routes/index.js"
              ],
              "tokenBudget": 80000
            }
            """,
            sampleCode: """
            // src/app.js
            const express = require('express');
            const cors = require('cors');
            const helmet = require('helmet');
            const { errorHandler } = require('./middleware/errors');
            const routes = require('./routes');

            const app = express();

            app.use(helmet());
            app.use(cors());
            app.use(express.json());

            app.use('/api', routes);
            app.use(errorHandler);

            module.exports = app;
            """
        ),
        LanguageTemplate(
            id: "rust",
            name: "Rust / Cargo",
            language: "Rust",
            icon: "gearshape.2.fill",
            filePatterns: ["src/**/*.rs", "Cargo.toml"],
            defaultStrategy: "smart-pack",
            sampleConfig: """
            {
              "name": "rust-cargo",
              "strategy": "smart-pack",
              "include": [
                "src/**/*.rs",
                "Cargo.toml"
              ],
              "exclude": [
                "target",
                "**/*_test.rs",
                "benches"
              ],
              "priority": [
                "src/main.rs",
                "src/lib.rs",
                "src/config.rs"
              ],
              "tokenBudget": 100000
            }
            """,
            sampleCode: """
            // src/main.rs
            use axum::{routing::get, Router};
            use std::net::SocketAddr;
            use tower_http::cors::CorsLayer;

            mod config;
            mod handlers;
            mod models;

            #[tokio::main]
            async fn main() {
                tracing_subscriber::init();

                let app = Router::new()
                    .route("/health", get(handlers::health))
                    .route("/api/items", get(handlers::list_items))
                    .layer(CorsLayer::permissive());

                let addr = SocketAddr::from(([0, 0, 0, 0], 3000));
                println!("Listening on {addr}");
                axum::Server::bind(&addr)
                    .serve(app.into_make_service())
                    .await
                    .unwrap();
            }
            """
        ),
        LanguageTemplate(
            id: "go",
            name: "Go / Chi",
            language: "Go",
            icon: "hare.fill",
            filePatterns: ["**/*.go", "go.mod", "go.sum"],
            defaultStrategy: "summary",
            sampleConfig: """
            {
              "name": "go-chi",
              "strategy": "summary",
              "include": [
                "**/*.go",
                "go.mod"
              ],
              "exclude": [
                "vendor",
                "**/*_test.go",
                "tmp"
              ],
              "priority": [
                "main.go",
                "cmd/**",
                "internal/server/**"
              ],
              "tokenBudget": 80000
            }
            """,
            sampleCode: """
            // main.go
            package main

            import (
                "log"
                "net/http"
                "github.com/go-chi/chi/v5"
                "github.com/go-chi/chi/v5/middleware"
            )

            func main() {
                r := chi.NewRouter()
                r.Use(middleware.Logger)
                r.Use(middleware.Recoverer)

                r.Get("/health", func(w http.ResponseWriter, r *http.Request) {
                    w.Write([]byte("ok"))
                })

                r.Route("/api", func(r chi.Router) {
                    r.Get("/items", listItems)
                    r.Post("/items", createItem)
                })

                log.Println("Server starting on :8080")
                http.ListenAndServe(":8080", r)
            }
            """
        ),
    ]
}
