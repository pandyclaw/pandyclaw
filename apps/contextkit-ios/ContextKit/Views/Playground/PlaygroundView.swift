import SwiftUI

struct PlaygroundView: View {
    @Environment(PlaygroundState.self) private var state
    @Environment(AuthViewModel.self) private var auth
    @State private var refreshTrigger = false
    @State private var showLimitAlert = false
    @State private var showPaywall = false

    var body: some View {
        @Bindable var state = state

        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Usage indicator
                    UsageIndicator(feature: "analysis", limit: 5, isPro: auth.isPro, icon: "cpu")

                    // Token count badge
                    TokenCountBadge()

                    // Code input
                    CodeInputView()

                    // Strategy picker
                    StrategyPicker()

                    // Budget slider
                    BudgetSlider()

                    // Sample snippets
                    SampleSnippetsSection()
                }
                .padding()
            }
            .dismissKeyboardOnTap()
            .refreshable {
                // Pull-to-refresh: reset playground state
                state.clear()
                refreshTrigger.toggle()
            }
            .background(Theme.background)
            .navigationTitle("Playground")
            .alert("Daily Limit Reached", isPresented: $showLimitAlert) {
                Button("Upgrade to Pro") { showPaywall = true }
                Button("OK", role: .cancel) {}
            } message: {
                Text("Free users can run 5 analyses per day. Upgrade to Pro for unlimited access.")
            }
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
    }
}

struct SampleSnippetsSection: View {
    @Environment(PlaygroundState.self) private var state
    @Environment(AuthViewModel.self) private var auth
    @State private var loadTrigger = false
    @State private var showLimitAlert = false
    @State private var showPaywall = false

    private let samples: [(name: String, code: String)] = [
        ("React Component", """
        import React, { useState, useEffect } from 'react';

        interface UserProfile {
          id: string;
          name: string;
          email: string;
          avatar: string;
          role: 'admin' | 'user' | 'moderator';
        }

        export function UserCard({ userId }: { userId: string }) {
          const [user, setUser] = useState<UserProfile | null>(null);
          const [loading, setLoading] = useState(true);

          useEffect(() => {
            fetch(`/api/users/${userId}`)
              .then(res => res.json())
              .then(data => {
                setUser(data);
                setLoading(false);
              });
          }, [userId]);

          if (loading) return <div className="animate-pulse h-24" />;
          if (!user) return <div>User not found</div>;

          return (
            <div className="rounded-lg border p-4">
              <img src={user.avatar} alt={user.name} className="w-12 h-12 rounded-full" />
              <h3 className="font-semibold">{user.name}</h3>
              <p className="text-sm text-gray-500">{user.email}</p>
              <span className="badge">{user.role}</span>
            </div>
          );
        }
        """),
        ("Python API", """
        from fastapi import FastAPI, HTTPException, Depends
        from pydantic import BaseModel
        from sqlalchemy.orm import Session
        from typing import List

        app = FastAPI()

        class ItemCreate(BaseModel):
            name: str
            description: str | None = None
            price: float
            category: str

        class ItemResponse(ItemCreate):
            id: int
            created_at: str

            class Config:
                from_attributes = True

        @app.get("/items", response_model=List[ItemResponse])
        async def list_items(
            skip: int = 0,
            limit: int = 20,
            category: str | None = None,
            db: Session = Depends(get_db)
        ):
            query = db.query(Item)
            if category:
                query = query.filter(Item.category == category)
            return query.offset(skip).limit(limit).all()

        @app.post("/items", response_model=ItemResponse, status_code=201)
        async def create_item(item: ItemCreate, db: Session = Depends(get_db)):
            db_item = Item(**item.model_dump())
            db.add(db_item)
            db.commit()
            db.refresh(db_item)
            return db_item
        """),
        ("Rust Handler", """
        use axum::{extract::State, Json};
        use serde::{Deserialize, Serialize};
        use sqlx::PgPool;

        #[derive(Serialize, Deserialize)]
        pub struct CreateTask {
            pub title: String,
            pub description: Option<String>,
            pub priority: Priority,
        }

        #[derive(Serialize, Deserialize, sqlx::Type)]
        #[serde(rename_all = "lowercase")]
        pub enum Priority { Low, Medium, High, Critical }

        pub async fn create_task(
            State(pool): State<PgPool>,
            Json(payload): Json<CreateTask>,
        ) -> Result<Json<Task>, AppError> {
            let task = sqlx::query_as!(
                Task,
                r#"INSERT INTO tasks (title, description, priority)
                   VALUES ($1, $2, $3)
                   RETURNING id, title, description, priority as "priority: Priority", created_at"#,
                payload.title,
                payload.description,
                payload.priority as Priority,
            )
            .fetch_one(&pool)
            .await?;

            Ok(Json(task))
        }
        """),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Sample Snippets", icon: "text.page.fill")

            ForEach(samples, id: \.name) { sample in
                Button {
                    if UsageLimits.shared.canUse("analysis", limit: 5, isPro: auth.isPro) {
                        UsageLimits.shared.increment("analysis")
                        state.loadSample(sample.code)
                        loadTrigger.toggle()
                    } else {
                        showLimitAlert = true
                    }
                } label: {
                    HStack {
                        Image(systemName: "play.circle.fill")
                            .foregroundStyle(Theme.emerald)
                            .accessibilityLabel("Load sample")
                        Text(sample.name)
                            .foregroundStyle(Theme.zinc200)
                        Spacer()
                        Text("\(sample.code.count / 4) tokens")
                            .font(.caption)
                            .foregroundStyle(Theme.zinc500)
                    }
                    .padding(12)
                    .background(Theme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Theme.cardBorder, lineWidth: 1)
                    )
                }
                .sensoryFeedback(.impact(flexibility: .solid), trigger: loadTrigger)
            }
        }
        .alert("Daily Limit Reached", isPresented: $showLimitAlert) {
            Button("Upgrade to Pro") { showPaywall = true }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Free users can run 5 analyses per day. Upgrade to Pro for unlimited access.")
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
}
