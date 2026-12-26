# Orca server en Docker

Servidor de [Orca](https://github.com/stablyai/orca) sin entorno gráfico, con Claude Code y Codex, para dirigir tus agentes desde el móvil o desde otro ordenador. [English below](#english).

Proyecto **no oficial**, sin relación con Stably AI, Anthropic ni OpenAI. Aquí solo está la receta: al construirla, tu equipo descarga cada programa de su origen y se aplican sus licencias.

Guía completa: [Orca: Claude Code, Codex y Gemini desde el móvil](https://www.ftorres.es/ia/orca-claude-code-codex-gemini-movil/).

## Requisitos

Linux x64 o arm64 con Docker y Compose v2. Los modelos se ejecutan en la nube de cada proveedor, con tu suscripción: **no hace falta GPU**.

| Uso | CPU | RAM | Disco SSD | `ORCA_MEMORY` |
|---|---|---|---|---|
| 1 o 2 agentes, proyectos ligeros | 2 núcleos | 4 GB | 20 GB | `3g` |
| 3 a 5 agentes | 4 núcleos | 8 GB | 40 GB | `6g` |
| Más de 5, o compilaciones pesadas | 8 núcleos | 16 GB | 80 GB | `12g` |

Es una recomendación, no un requisito oficial. Medido: unos 490 MB en reposo y 570 MB con tres sesiones de Claude Code abiertas sin tarea. Lo que más consume son las pruebas y compilaciones que lanzan los agentes.

## Uso

```bash
git clone https://github.com/ftorres-10cero/orca-server-docker.git
cd orca-server-docker
cp .env.example .env      # ajusta memoria, zona horaria y agentes
docker compose up -d --build
sudo systemctl enable docker
```

Inicia sesión con tu suscripción (abre en tu navegador la dirección que muestran):

```bash
docker compose exec orca claude
docker compose exec orca codex login --device-auth
```

Empareja, con la dirección de tu servidor en Tailscale o en la red local:

```bash
docker compose exec orca orca-ide pair --mobile --address 100.64.1.20   # móvil
docker compose exec orca orca-ide pair --address 100.64.1.20            # otro Orca
```

Actualiza:

```bash
docker compose build --pull --no-cache && docker compose up -d
```

## Seguridad

- De serie, Orca lanza los agentes **sin pedir confirmación**. Cámbialo en Settings → Agents → Agent Permissions → Manual.
- No abras el puerto 6768 a internet. Usa Tailscale, WireGuard o la red local.
- El enlace de emparejamiento es una contraseña.
- No montes el socket de Docker ni tu carpeta personal.
- El contenedor usa la red del servidor: los agentes llegan a los servicios locales.
- `docker compose down` conserva los datos; `down -v` borra proyectos, sesiones y emparejamientos.

## English

Unofficial recipe to run a headless [Orca](https://github.com/stablyai/orca) server with Claude Code and Codex. Models run in each provider's cloud with your subscription, so no GPU is needed. Linux only (`network_mode: host`).

Suggested sizing: 2 cores / 4 GB for 1–2 agents, 4 cores / 8 GB for 3–5, 8 cores / 16 GB beyond that or for heavy builds. Set `ORCA_MEMORY` below your total RAM.

```bash
cp .env.example .env
docker compose up -d --build
docker compose exec orca claude
docker compose exec orca codex login --device-auth
docker compose exec orca orca-ide pair --mobile --address <tailscale-or-lan-ip>
```

Orca starts agents without permission prompts by default. Never expose port 6768 to the internet. `docker compose down -v` deletes your projects, logins and pairings.

## Licencia / License

[Apache-2.0](LICENSE), solo para los ficheros de este repositorio / for the files in this repository only.
