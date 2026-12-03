# Installation Guide

## Requirements

- Python 3.12 or higher
- [uv](https://docs.astral.sh/uv/) (recommended) or pip
- git, to install from the repository

COD3S Data is distributed as source, from its GitHub repository
<https://github.com/edgemind-sas/cod3s-data>. It is not published on PyPI, and there is no
pre-built Docker image: install from a release tag, or from a source tree.

## Installation Methods

### From the GitHub repository (recommended)

Install a release by its tag:

```bash
uv pip install "cod3s-data @ git+https://github.com/edgemind-sas/cod3s-data@v1.0.0"
# or
pip install "cod3s-data @ git+https://github.com/edgemind-sas/cod3s-data@v1.0.0"
```

Extras go in brackets, as usual:

```bash
uv pip install "cod3s-data[observatory,influxdb,mqtt] @ git+https://github.com/edgemind-sas/cod3s-data@v1.0.0"
```

In a project managed by uv, declare it as a dependency pinned to the tag:

```bash
uv add "cod3s-data[observatory] @ git+https://github.com/edgemind-sas/cod3s-data" --tag v1.0.0
```

### From a source tree

Clone the repository at a release tag — or unpack a release archive — and
install from the directory:

```bash
git clone --branch v1.0.0 https://github.com/edgemind-sas/cod3s-data.git
cd cod3s-data
uv sync --all-extras          # development environment, pinned by uv.lock
# or, without uv
pip install -e ".[dev]"
```

The built Observatory UI is committed under `cod3s_data/observatory/static/`,
so Node.js is only needed to change the frontend.

## Verify Installation

Check that the CLI is installed correctly:

```bash
cod3s-data --version
```

You should see:
```
COD3S Data Framework v1.0.0
```

## Optional Dependencies

Each extra below is added to whichever install command you use above — for
example `"cod3s-data[observatory] @ git+…"` from the repository, or
`pip install -e ".[observatory]"` from a source tree.

### Observatory (Web UI)

Extra `observatory`. Adds FastAPI, uvicorn and websockets, and enables the
Observatory UI served at <http://localhost:8765>. See [Observatory](observatory.md).

### InfluxDB Destination

Extra `influxdb`. Adds `influxdb-client[async]`, required by the `influxdb`
destination. A local server for development:

```bash
docker compose -f docker-compose.influxdb.yml up -d
```

### MQTT Source and Destination

Extra `mqtt`. Adds `aiomqtt`, required by the `mqtt` source and the `mqtt`
destination. A local broker for development:

```bash
docker compose -f docker-compose.mqtt.yml up -d
```

Both compose files are for local tests: fixed credentials, no TLS.

### Development Tools

Extra `dev`. This includes:
- pytest (testing framework)
- pytest-asyncio (async test support)
- pytest-cov (code coverage)
- mypy (type checking)
- ruff (linting and formatting)

## Docker

Build the image from a source tree, at the repository root:

```bash
docker build -t cod3s-data .
```

Run a pipeline mounted into the container:

```bash
docker run -v $(pwd)/examples:/app/examples cod3s-data run examples/simple_pipeline.yaml
```

The image installs the core package only. To use the Observatory, InfluxDB or
MQTT in a container, change the install line of the `Dockerfile` to
`pip install --no-cache-dir ".[observatory,influxdb,mqtt]"`.

## Troubleshooting

### Python Version Issues

If you get a "requires Python >=3.12" error, make sure you have Python 3.12+ installed:

```bash
python --version
```

### Permission Errors

On Linux/macOS, install into a virtual environment rather than system-wide:

```bash
python -m venv .venv
source .venv/bin/activate  # On Windows: .venv\Scripts\activate
pip install "cod3s-data @ git+https://github.com/edgemind-sas/cod3s-data@v1.0.0"
```

### Import Errors

If you get import errors, ensure your virtual environment is activated and the package is installed:

```bash
pip list | grep cod3s-data
```

## Next Steps

- Read the [Quick Start Guide](quickstart.md)
- Explore the [Example Pipelines](../examples/README.md)
- Review the [API Reference](api-reference.md)
