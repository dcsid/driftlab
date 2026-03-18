def test_event_ingestion_accepts_batch(client):
    payload = {
        "events": [
            {
                "user_id": "user_1",
                "event_name": "button_clicked",
                "properties": {"screen": "home"},
                "experiment_context": {"assignments": {"home_cta_copy": "A"}},
                "platform": "android",
                "app_version": "1.0.0",
            },
            {
                "user_id": "user_2",
                "event_name": "task_created",
                "properties": {"count": 1},
                "experiment_context": {"assignments": {"home_cta_copy": "B"}},
                "platform": "ios",
                "app_version": "1.0.0",
            },
        ]
    }

    response = client.post("/api/v1/events", json=payload)
    assert response.status_code == 201
    assert response.json()["inserted_count"] == 2
