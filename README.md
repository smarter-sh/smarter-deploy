# Smarter Deploy

[![Docker Hub](https://img.shields.io/docker/pulls/mcdaniel0073/smarter?label=Docker%20Hub&logo=docker)](https://hub.docker.com/r/mcdaniel0073/smarter)
[![Artifact Hub](https://img.shields.io/endpoint?url=https://artifacthub.io/badge/repository/project-smarter)](https://artifacthub.io/packages/search?repo=project-smarter)
[![License: GNU AGPL v3](https://img.shields.io/badge/License-AGPL_v3-blue.svg)](https://www.gnu.org/licenses/agpl-3.0)
[![hack.d Lawrence McDaniel](https://img.shields.io/badge/hack.d-Lawrence%20McDaniel-orange.svg)](https://lawrencemcdaniel.com)

**Smarter is a platform for managing and orchestrating AI resources.** This repository contains deployment tools
to help you get the Smarter platform running locally using Docker.

Features:

- declarative manifest based resource management
- command-line interface for Windows, macOS, Linux and Docker
- rest api
- web console / prompt engineer workbench
- extensible: PyPi, NPM, VS Code Extension and more
- publicly accessible [online documentation](https://docs.smarter.sh/) and self onboarding resources
- open source UI components for jump starting projects

**Smarter** is a yaml manifest-based approach to managing the disparate resources that are required for creating and managing AI resources that integrate to other enterprise resources like REST Api's and Sql databases. And it gives prompt engineering teams an intuitive workbench approach to designing, prototyping, testing, deploying and managing powerful AI resources for common corporate use cases including agentic workflows, customer facing chat solutions, and more.

**Smarter** provides seamless integration and interoperation between LLMs from DeepSeek, Google AI, Meta AI and OpenAI. It is LLM provider-agnostic, and provides seamless integrations to a continuously evolving list of value added services for security management, prompt content moderation, audit, cost accounting, and workflow management. **Smarter** is cloud native and runs locally, on Kubernetes, on-site in your data center or in the cloud.

## Prerequisites and Minimum System Requirements

Before you begin, make sure you have:

- 40Gib of available drive space
- for Mac: Version 12 (Monterey), Apple Silicon (M1 or newer) or Intel CPU with support for virtualization
- for Windows: Windows 10 64-bit, 64-bit processor with Second Level Address Tranlation (SLAT), 8Gib of RAM, Windows Subsystem for Linux 2 if running Windows Home Editions.
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running (includes Docker Compose)
- Basic familiarity with using the terminal/command prompt
- (Optional) A Git client if you want to clone this repository

### Docker Desktop

You should run the following checks in a terminal window to ensure that you have the Docker command-line tools installed and running in addition to Docker Desktop itself.

```console
docker --version
docker-compose --version
```

If you get results from both of these then you're good to go. If not, then you'll need to do some trouble shooting first. In my case I had to go to the Advanced settings of Docker Desktop, and fiddle with the radio button that toggles between the default 'system' installation of the CLI tools, and the 'User' alternative option. Toggling back and forth, and clicking the 'Apply' button each time eventually got it working for me. Moreover, I had some old versions of Docker cli tools from years past which I had to delete, as these also were wreaking havoc in my development environment. Another check (for macOS), while we're on this topic, is to check the contents of `/usr/local/bin` to see if both docker and docker-compose are present. If not, then you definitely have work to do.

#### Docker Resource Requirements

- memory: 4Gib
- Swap: 4Gib
- cpu: 2
- disk storage: 40Gib


## Quickstart: Run Smarter Locally with Docker

This guide will help you deploy Smarter on your local machine using Docker Desktop. You can get up and running in about 10 minutes!

[![Up and Running in Less Than 10 Minutes](https://img.youtube.com/vi/El8L6zgGyRU/hqdefault.jpg)](https://youtu.be/El8L6zgGyRU)

### 1. Install Docker Desktop

If you haven't already, download and install [Docker Desktop](https://www.docker.com/products/docker-desktop/). This will also install Docker Compose.

### 2. Clone the repository

```console
git clone https://github.com/smarter-sh/smarter-deploy.git
cd smarter-deploy
```

### 3. Add Your API Key

```console
make                # creates .env, with a new encryption key, and the bootstrap-secrets folder
printf %s 'sk-...' > bootstrap-secrets/openai_api_key
```

Replace `sk-...` with your own [OpenAI API key](https://platform.openai.com/api-keys). The platform runs without one, but OpenAI is the default LLM provider, and most of the example resources use it.

**Important:**

- LLM provider API keys are not `.env` variables. Each is a file in the `bootstrap-secrets` folder, named after its Smarter Secret, e.g. `openai_api_key` or `anthropic_api_key`. [.env.example](./.env.example) lists every name. Both `.env` and `bootstrap-secrets` are gitignored.
- Keep your [.env](./.env.example) file. Its encryption key is what decrypts the API keys that Smarter stores. Its other settings are optional for running locally, and are documented inline.
- Upgrading from a version before v1.0.0? Smarter now ignores variables such as `SMARTER_APP_PROVIDER_OPENAI_API_KEY`. Move each value into its file, then delete the variables from `.env`.

### 4. Initialize the Application

This step does the following:

- pulls the Docker containers (takes around 5 minutes)
- sets up the MariaDB database tables (takes around 3 minutes)
- stores your API keys as Smarter Secrets, and seeds the platform with test data: (takes around 2 minutes)

SMARTER_IMAGE_TAG is an environment variable for optionally specifying a Docker image tag. Managed tags and tag patters include:

- latest
- alpha
- beta
- v[major].[minor].[patch]

START DOCKER DESKTOP

```console
export SMARTER_IMAGE_TAG='latest' # or some other tag
make init
```

### 5. Start the Application

Run the following command to start all Docker containers and launch the web server:

```console
make run
```

- The web console will be available at: [http://127.0.0.1:9357/](http://127.0.0.1:9357/) or [http://localhost:9357](http://localhost:9357)
- If you see a login screen, your deployment is working!

### 6. Log In

Go to [http://localhost:9357/login/](http://localhost:9357/login/) and log in with:

- **Username:** `admin@example.com` (or `admin@` your `SMARTER_PLATFORM_ROOT_DOMAIN`, if you set one in `.env`)
- **Password:** `smarter`

> **Note:** These are default credentials for local testing. You should change them for any production or public-facing deployment.

### 7. Download the Smarter Command-Line Interface

You'll need to download, install and configure the cli in order to manage AI resources. Get the cli here, at [smarter.sh/cli](https://smarter.sh/cli).

## Configuration

The Smarter platform defaults should be sufficient for running locally for "tire kicking" and
hacking purposes.

To configure for deployment to AWS, use the `.env` to modify any settings value.

- Smarter settings (see [smarter/smarter/common/conf.py](https://github.com/smarter-sh/smarter/blob/main/smarter/smarter/common/conf.py#L377)) should be prefixed with `SMARTER_`. For example, to set the `ROOT_DOMAIN`, you would set, `SMARTER_PLATFORM_ROOT_DOMAIN=mydomain.com`

- Django settings, including those of 3rd party Django packages included in settings.INSTALLED_APPS should be prefixed with `DJANGO_`. Django settings that exist in [smarter/smarter/settings/base.py](https://github.com/smarter-sh/smarter/blob/main/smarter/smarter/settings/base.py)
will be cast to the same data types. For any other Django settings that you add to `.env`,
Smarter will attempt to analyze the value and cast it to one of: int, float, datetime, list, dict, or str. For example, to set
Django's `ENGINE` to postgress you would set, `DJANGO_ENGINE=django.db.backends.postgresql`.

**Note**: values that you include in `.env` will override both Smarter as well as Django default settings.

## Install on AWS EKS

This repository also deploys Smarter to AWS EKS, in two kinds of installation:

- **Dedicated**: one customer's own Smarter, e.g. `ubc.smarter.sh` and its alpha environment,
  `alpha.ubc.smarter.sh`, in the namespaces `smarter-ubc-prod` and `smarter-ubc-alpha`, in whichever AWS region
  is closest to the customer.
- **Multi-tenant**: one per AWS region, named after the region as the AWS console is:
  `ca-central-1.console.smarter.sh`, `us-east-2.console.smarter.sh` and `eu-central-2.console.smarter.sh`, in the
  namespace `smarter-console-prod` of the region's EKS cluster, and an alpha environment, e.g.
  `alpha.us-east-2.console.smarter.sh`, in `smarter-console-alpha`.

The Deploy workflow, [.github/workflows/deploy.yml](./.github/workflows/deploy.yml), installs a release of
Smarter in every prod environment when smarter's Build workflow releases a version on main (it sends this
repository a `smarter-release` event with the release's tag), or in one environment, by its host, when you run it
from the Actions tab with a release's tag, e.g. `v1.7.0`, or with `latest` or a blank tag for the newest release.
smarter-sh/smarter itself deploys nothing.

It doesn't have a deploy procedure of its own. It checks out [smarter-sh/smarter](https://github.com/smarter-sh/smarter)
at the release's tag and runs that release's deploy action, which matches the release's Helm chart, with the
environment's settings. The image comes from Docker Hub, `mcdaniel0073/smarter:<tag>`, and the cluster pulls it
through its ECR pull-through cache.

### Before the first deployment

1. Build the installation's AWS resources with [smarter-infrastructure](https://github.com/smarter-sh/smarter-infrastructure):
   the cluster in `aws/regions/<region>/stack` (except in ca-central-1, whose cluster exists), then the
   environment in `aws/regions/<region>/<installation>/<environment>`, e.g. `console/prod` or `ubc/alpha`.
2. Create a GitHub Environment named after the environment's host, e.g. `us-east-2.console.smarter.sh`
   (Settings, Environments), and give it these secrets. Their values are in smarter-infrastructure's
   outputs for the environment.

   | Secret                    | Value                                                              |
   | ------------------------- | ------------------------------------------------------------------ |
   | `EKS_CLUSTER_NAME`        | The region's EKS cluster                                           |
   | `AWS_ACCESS_KEY_ID`       | The deploy user's key, which may run helm upgrade in the namespace |
   | `AWS_SECRET_ACCESS_KEY`   | Its secret                                                         |
   | `AWS_IAM_ROLE_ARN`        | The pods' IRSA role, `...-smarter-irsa`                            |
   | `AWS_BACKUP_IAM_ROLE_ARN` | The MariaDB backup's IRSA role                                     |

   The environment that runs the Slack bot (its file sets `SLACK_BOT_ENABLED=true`) also needs
   `SLACK_APP_TOKEN` and `SLACK_BOT_AGENT_URL`. An Environment's `DEBUG_MODE` secret replaces its file's
   `DEBUG_MODE`. An environment that already exists keeps its values: copy them from wherever it was deployed
   from before.

   The key that encrypts each environment's Smarter Secrets isn't a GitHub secret: smarter-infrastructure
   generates it once per environment, in the Kubernetes Secret `smarter-fernet-encryption-key` in its
   namespace, and the deployment reads it from there. A deployment stops if the Secret doesn't exist.

3. Give the repository the secrets that every environment shares: the LLM providers' API keys
   (`OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, ...), `DOCKERHUB_USERNAME`, `SLACK_BOT_TOKEN`, `DEPLOY_NOTIFY_EMAILS`
   (who gets the "deployed" email), the branding and the social login settings. The workflow passes the same secrets that smarter's own Deploy workflow does, and lists
   them by name. A GitHub Environment's secret replaces the repository's secret of the same name, for that
   environment.
4. Add the environment's settings file (below), and its host to the workflow's `host` options.

### Settings

Each environment's settings are in [installations/](./installations), one file per environment, named after
its host: its domain, its namespace, the image, the replicas and its features. They are public, so they hold
no secret. An alpha environment's file is a copy of prod's, with `ENVIRONMENT=alpha`.

## Troubleshooting & FAQ

**Docker not running?**

- Make sure Docker Desktop is open and running before you use any `make` commands.

**Port already in use?**

- If you get an error about port 9357, make sure nothing else is running on that port, or change the port in your [.env](./.env.example) and Docker configuration.

**.env file issues?**

- Double-check that your [.env](./.env.example) file exists in the project root and contains all required variables.

**Still stuck?**

- Verify that your OpenAI API key is in the file `bootstrap-secrets/openai_api_key`, in the root of the repository. If you add or change it after `make init`, run `docker exec smarter-api python manage.py initialize_platform` while the platform is running.
- Try running `docker compose ps` to see the status of your containers.
- Check the Docker Desktop dashboard for error logs.
- Ask for help: [Lawrence McDaniel](https://lawrencemcdaniel.com/contact)

---

## What to Expect

- After running `make run`, you should see the Smarter web console at [http://127.0.0.1:9357/](http://127.0.0.1:9357/).
- The login page should load without errors.
- If you encounter issues, see the troubleshooting section above.

---

## Optional Kubernetes Deployment

See [Kubernetes Deployment Instructions](./docs/KUBERNETES.md).

## Documentation

See [docs/](./docs/)

## Contributing

Please see the [CONTRIBUTING](./.github/CONTRIBUTING.md) page, the [project documentation](./docs/) and these tutorials:
