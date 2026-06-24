from __future__ import annotations

import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText
from typing import Optional


class EmailSender:
    def __init__(self, smtp_server: str, port: int, username: str, password: str) -> None:
        self.smtp_server = smtp_server
        self.port = port
        self.username = username
        self.password = password

    def send(self, to_addr: str, subject: str, body: str, html: bool = False) -> None:
        message = MIMEMultipart("alternative") if html else MIMEMultipart()
        message["From"] = self.username
        message["To"] = to_addr
        message["Subject"] = subject

        content_type = "html" if html else "plain"
        message.attach(MIMEText(body, content_type))

        with smtplib.SMTP(self.smtp_server, self.port) as server:
            server.starttls()
            server.login(self.username, self.password)
            server.sendmail(self.username, [to_addr], message.as_string())
