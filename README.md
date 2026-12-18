# OpsBoard: AWS DevOps & AI-Powered Incident Analysis Platform

OpsBoard is a microservices-based application built to practise and demonstrate real-world AWS DevOps concepts. It provides an internal dashboard to track application deployments and incidents, process event-driven notifications, and monitor application infrastructure.

The project focuses on building an AWS platform around a small application, covering containerization, infrastructure as code, CI/CD, networking, monitoring, messaging, and AI-assisted incident analysis.

## Services

| Service | Type | Technology | Purpose |
|---|---|---|---|
| `deploy-service` | REST API | Flask, Python | Manages deployment records and publishes deployment events. |
| `incident-service` | REST API | Flask, Python | Creates and manages incidents and publishes incident events. |
| `notifier` | Background worker | Python, SQS, SNS | Consumes messages from SQS and sends email notifications through SNS. |
| `frontend` | Static web application | HTML, CSS, JavaScript | Provides the OpsBoard dashboard for deployments and incidents. |
| `ai-incident-analyzer` | AI-powered REST API | Flask, Python, Groq API | Analyses application logs and generates incident summaries, potential root causes, impact assessments, and troubleshooting recommendations. |

The three core backend services (`deploy-service`, `incident-service`, and `notifier`) are deployed on AWS ECS Fargate.

The `ai-incident-analyzer` is currently being developed and tested locally using Docker Compose. It is not yet deployed on AWS.

## Architecture

### AWS application architecture

```text
                         Browser
                            |
                        CloudFront
                       /          \
                Default Route    /api/*
                     |              |
                  S3 Bucket        ALB
               (Frontend UI)       |
                             Path-based Routing
                               /       \
                       /api/deployments  /api/incidents
                             |                |
                       deploy-service   incident-service
                             |                |
                             +-------+--------+
                                     |
                                RDS PostgreSQL
                              (Separate Databases)
                                     |
                              SNS Events Topic
                                     |
                                  SQS Queue
                                     |
                                Dead Letter Queue
                                     |
                                  Notifier
                                     |
                                SNS Alerts Topic
                                     |
                                Email Alerts
```

### AI Incident Analyzer (local development)

```text
             Application Logs
                    |
                    v
          AI Incident Analyzer
              Flask API
                    |
               /analyze
                    |
                    v
                Groq API
                (LLM)
                    |
                    v
            