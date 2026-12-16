# pipeline-lab

Лабораторная «Сквозной пайплайн — от коммита до деплоя» по курсу
«Инструменты промышленной разработки».

```
git push / git tag v*
  → GitHub Actions: lint-test → docker (build → Trivy → push в GHCR) → smoke
  → Artifactory: docker (virtual) → docker-staging-local → docker-release-local
  → docker compose up из release-репозитория
```

## Что где лежит

| Путь | Что это |
|---|---|
| `app/` | Flask-приложение, тесты, Dockerfile |
| `.github/workflows/ci.yml` | пайплайн: lint, тесты, сборка, Trivy, публикация, smoke |
| `.trivyignore` | исключения для Trivy |
| `docker-compose.yml` | стенд JFrog Container Registry + PostgreSQL |
| `docker-compose.deploy.yml` | деплой приложения из release-репозитория |
| `scripts/promote.sh` | staging → release |
| `lesson1/`, `lesson2/`, `templates/`, `jenkins-demo/`, `slides.html` | исходные материалы лабораторной |

## Как запустить

Нужны Docker, Python 3.10+, jfrog CLI (`jf c add` на `http://localhost:8082`).

```bash
# проверки, которые делает CI
cd app
python3 -m venv venv && . venv/bin/activate
pip install -r requirements-dev.txt
ruff check .
pytest tests -v
cd ..

# стенд реестра: UI на localhost:8082, docker-репозитории на localhost:8081
docker compose up -d
```

В Artifactory нужны репозитории: remote `docker-ghcr` (URL `https://ghcr.io`),
virtual `docker` поверх него, local `docker-staging-local` и `docker-release-local`.

## Выпуск версии

```bash
git tag v1.0.1 && git push origin v1.0.1    # пайплайн соберёт образ 1.0.1
docker login localhost:8081
scripts/promote.sh 1.0.1                    # staging → release
APP_TAG=1.0.1 docker compose -f docker-compose.deploy.yml up -d
curl localhost:8080                         # {"service":"demo-app","version":"1.0.1",...}
```

Откат — тот же `up -d` с предыдущим тегом: `APP_TAG=1.0.0 docker compose -f docker-compose.deploy.yml up -d`.
