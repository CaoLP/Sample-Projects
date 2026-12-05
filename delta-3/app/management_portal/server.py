from __future__ import annotations

import os
import socket
import sqlite3
from datetime import datetime
from pathlib import Path
from typing import Any

from flask import Flask, jsonify, redirect, render_template_string, request, send_from_directory, url_for
from werkzeug.utils import secure_filename

BASE_DIR = Path(__file__).resolve().parent
UPLOAD_DIR = BASE_DIR / "uploads"
DATABASE = BASE_DIR / "aquasentinel_portal.db"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 250 * 1024 * 1024


def db() -> sqlite3.Connection:
    connection = sqlite3.connect(DATABASE)
    connection.row_factory = sqlite3.Row
    return connection


def init_db() -> None:
    with db() as connection:
        connection.executescript(
            """
            CREATE TABLE IF NOT EXISTS reports (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                description TEXT NOT NULL,
                station_name TEXT NOT NULL,
                location_name TEXT NOT NULL,
                member_name TEXT NOT NULL,
                access_role TEXT NOT NULL,
                media_type TEXT NOT NULL,
                attachment TEXT,
                created_at TEXT NOT NULL,
                status TEXT NOT NULL DEFAULT 'Mới'
            );

            CREATE TABLE IF NOT EXISTS calls (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                member_name TEXT NOT NULL,
                station_name TEXT NOT NULL,
                phone_number TEXT NOT NULL,
                created_at TEXT NOT NULL,
                status TEXT NOT NULL DEFAULT 'Chưa xử lý'
            );
            """
        )


DASHBOARD_TEMPLATE = r"""
<!doctype html>
<html lang="vi">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>AquaSentinel_AI – Cổng quản lý môi trường</title>
  <style>
    :root { --navy:#052a4a; --blue:#087ea0; --teal:#08a987; --bg:#eef8fb; --danger:#e84a5f; --muted:#6f8792; }
    * { box-sizing: border-box; }
    body { margin:0; font-family: Inter, Segoe UI, Arial, sans-serif; background:linear-gradient(135deg,#f8fcfe,#e9f8f7,#e8f2fb); color:#123f53; }
    header { background:linear-gradient(120deg,#052f5e,#087e9f,#08a987); color:white; padding:24px 5vw; box-shadow:0 18px 40px rgba(5,42,74,.18); }
    .brand { display:flex; align-items:center; gap:14px; }
    .drop { width:54px; height:54px; border-radius:18px; display:grid; place-items:center; background:rgba(255,255,255,.15); font-size:30px; }
    header h1 { margin:0; font-size:28px; }
    header p { margin:6px 0 0; opacity:.78; }
    main { width:min(1180px,92vw); margin:28px auto 60px; }
    .stats { display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); gap:14px; margin-bottom:22px; }
    .stat,.card { background:rgba(255,255,255,.94); border:1px solid #d9ebef; border-radius:24px; box-shadow:0 12px 30px rgba(5,42,74,.07); }
    .stat { padding:18px; }
    .stat b { display:block; font-size:30px; margin-top:7px; color:var(--blue); }
    h2 { margin:28px 0 13px; }
    .grid { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:16px; }
    .card { padding:18px; }
    .meta { color:var(--muted); font-size:13px; line-height:1.55; }
    .badge { display:inline-block; border-radius:999px; padding:6px 10px; font-size:12px; font-weight:700; background:#e4f7f1; color:#07866f; }
    .badge.new { background:#ffe9ed; color:var(--danger); }
    .media { width:100%; max-height:320px; object-fit:cover; border-radius:16px; margin-top:12px; background:#e7f0f3; }
    video.media { background:#082f49; }
    .actions { margin-top:14px; display:flex; gap:8px; flex-wrap:wrap; }
    button { border:0; padding:10px 14px; border-radius:14px; color:white; background:var(--blue); cursor:pointer; font-weight:700; }
    .empty { padding:35px; text-align:center; color:var(--muted); }
    footer { text-align:center; color:var(--muted); padding:25px; }
    @media (max-width:760px) { .grid,.stats { grid-template-columns:1fr; } header h1 { font-size:23px; } }
  </style>
</head>
<body>
<header>
  <div class="brand"><div class="drop">💧</div><div><h1>AquaSentinel_AI</h1><p>Cổng tiếp nhận phản ánh của đơn vị quản lý môi trường</p></div></div>
</header>
<main>
  <section class="stats">
    <div class="stat">Tổng phản ánh<b>{{ reports|length }}</b></div>
    <div class="stat">Phản ánh mới<b>{{ new_reports }}</b></div>
    <div class="stat">Yêu cầu gọi<b>{{ calls|length }}</b></div>
  </section>

  <h2>Phản ánh hiện trường</h2>
  {% if reports %}
  <section class="grid">
    {% for item in reports %}
    <article class="card">
      <div style="display:flex;justify-content:space-between;gap:12px;align-items:flex-start">
        <div><strong>#{{ item['id'] }} – {{ item['station_name'] }}</strong><div class="meta">{{ item['location_name'] }}</div></div>
        <span class="badge {{ 'new' if item['status']=='Mới' else '' }}">{{ item['status'] }}</span>
      </div>
      <p>{{ item['description'] or 'Không có mô tả.' }}</p>
      <div class="meta">Người gửi: {{ item['member_name'] }} · {{ item['access_role'] }}<br>{{ item['created_at'] }}</div>
      {% if item['attachment'] %}
        {% if item['media_type']=='video' %}
          <video class="media" controls src="{{ url_for('uploaded_file', filename=item['attachment']) }}"></video>
        {% else %}
          <img class="media" src="{{ url_for('uploaded_file', filename=item['attachment']) }}" alt="Ảnh hiện trường">
        {% endif %}
      {% endif %}
      <form class="actions" method="post" action="{{ url_for('update_report_status', report_id=item['id']) }}">
        <button name="status" value="Đang xử lý">Đang xử lý</button>
        <button name="status" value="Đã xử lý" style="background:#08a987">Đã xử lý</button>
      </form>
    </article>
    {% endfor %}
  </section>
  {% else %}<div class="card empty">Chưa có phản ánh nào được gửi tới máy chủ.</div>{% endif %}

  <h2>Yêu cầu liên hệ khẩn</h2>
  {% if calls %}
  <section class="grid">
    {% for item in calls %}
    <article class="card">
      <strong>📞 {{ item['member_name'] }}</strong>
      <div class="meta">Trạm: {{ item['station_name'] }}<br>Số liên hệ: {{ item['phone_number'] }}<br>{{ item['created_at'] }}</div>
      <span class="badge {{ 'new' if item['status']=='Chưa xử lý' else '' }}">{{ item['status'] }}</span>
      <form class="actions" method="post" action="{{ url_for('update_call_status', call_id=item['id']) }}">
        <button name="status" value="Đã liên hệ" style="background:#08a987">Đánh dấu đã liên hệ</button>
      </form>
    </article>
    {% endfor %}
  </section>
  {% else %}<div class="card empty">Chưa có yêu cầu gọi khẩn.</div>{% endif %}
</main>
<footer>AquaSentinel_AI · Dữ liệu được lưu cục bộ trên máy tính này</footer>
</body>
</html>
"""


@app.get("/")
def dashboard() -> str:
    with db() as connection:
        reports = connection.execute("SELECT * FROM reports ORDER BY id DESC").fetchall()
        calls = connection.execute("SELECT * FROM calls ORDER BY id DESC").fetchall()
    new_reports = sum(1 for item in reports if item["status"] == "Mới")
    return render_template_string(
        DASHBOARD_TEMPLATE,
        reports=reports,
        calls=calls,
        new_reports=new_reports,
    )


@app.post("/api/reports")
def create_report() -> Any:
    uploaded = request.files.get("attachment")
    saved_name: str | None = None
    if uploaded and uploaded.filename:
        original = secure_filename(uploaded.filename)
        stamp = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
        saved_name = f"{stamp}_{original}"
        uploaded.save(UPLOAD_DIR / saved_name)

    created_at = request.form.get("createdAt") or datetime.now().isoformat(timespec="seconds")
    with db() as connection:
        cursor = connection.execute(
            """
            INSERT INTO reports(
                description, station_name, location_name, member_name,
                access_role, media_type, attachment, created_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                request.form.get("description", ""),
                request.form.get("stationName", "Không rõ trạm"),
                request.form.get("locationName", "Không rõ vị trí"),
                request.form.get("memberName", "Người dân"),
                request.form.get("accessRole", "Người dân"),
                request.form.get("mediaType", "image"),
                saved_name,
                created_at,
            ),
        )
        report_id = cursor.lastrowid
    return jsonify({"success": True, "id": report_id})


@app.post("/api/calls")
def create_call() -> Any:
    payload = request.get_json(silent=True) or {}
    with db() as connection:
        cursor = connection.execute(
            """
            INSERT INTO calls(member_name, station_name, phone_number, created_at)
            VALUES (?, ?, ?, ?)
            """,
            (
                payload.get("memberName", "Người dân"),
                payload.get("stationName", "Không rõ trạm"),
                payload.get("phoneNumber", ""),
                payload.get("createdAt") or datetime.now().isoformat(timespec="seconds"),
            ),
        )
        call_id = cursor.lastrowid
    return jsonify({"success": True, "id": call_id})


@app.post("/reports/<int:report_id>/status")
def update_report_status(report_id: int):
    status = request.form.get("status", "Đang xử lý")
    with db() as connection:
        connection.execute("UPDATE reports SET status=? WHERE id=?", (status, report_id))
    return redirect(url_for("dashboard"))


@app.post("/calls/<int:call_id>/status")
def update_call_status(call_id: int):
    status = request.form.get("status", "Đã liên hệ")
    with db() as connection:
        connection.execute("UPDATE calls SET status=? WHERE id=?", (status, call_id))
    return redirect(url_for("dashboard"))


@app.get("/uploads/<path:filename>")
def uploaded_file(filename: str):
    return send_from_directory(UPLOAD_DIR, filename)


def local_ip() -> str:
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
            sock.connect(("8.8.8.8", 80))
            return sock.getsockname()[0]
    except OSError:
        return "127.0.0.1"


if __name__ == "__main__":
    init_db()
    ip = local_ip()
    print("\nAquaSentinel_AI management portal")
    print(f"Open on this PC: http://127.0.0.1:8080")
    print(f"Enter in Flutter Settings: http://{ip}:8080\n")
    app.run(host="0.0.0.0", port=8080, debug=False)
