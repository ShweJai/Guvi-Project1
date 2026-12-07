# devops-build – React app on AWS EC2 with Docker, Jenkins and Docker Hub

The pre-built React app in `build/` is served by Nginx in Docker on **port 80**, built and pushed to **Docker Hub** by **Jenkins**, and deployed to an **AWS EC2** instance with Docker Compose. **Uptime Kuma** monitors the site.

## Submission

| | |
|---|---|
| GitHub repo | https://github.com/ShweJai/Guvi-Project1 |
| Deployed site | http://34.239.73.202 |
| Docker images | `nithishraja1611/dev` (public), `nithishraja1611/prod` (private) |
| Jenkins | http://34.239.73.202:8080 (restricted to the admin IP) |
| Uptime Kuma | http://34.239.73.202:3001 (restricted to the admin IP) |

## Files

| File | Purpose |
|---|---|
| `Dockerfile` | Nginx image serving `build/` on port 80, with a health check |
| `nginx.conf` | SPA routing (refreshing any route works) |
| `docker-compose.yml` | Runs the image as `react-app` on port 80, restarts automatically |
| `build.sh` | Builds the image; `dev` branch → `nithishraja1611/dev`, `master` → `nithishraja1611/prod` |
| `deploy.sh` | Runs the image on the server with Docker Compose and checks the site answers on port 80 |
| `server-setup.sh` | One-time EC2 setup: swap, Docker, Jenkins LTS, Uptime Kuma |
| `jenkins/DevOpsbuild-config.xml` | Export of the Jenkins job configuration |
| `Jenkins-execute-shell.txt` | The Jenkins "Execute shell" build step |
| `.dockerignore`, `.gitignore` | Keep scripts, docs and secrets out of the image and the repo |

## Docker

```bash
docker build -t devops-build .
IMAGE=devops-build docker compose up -d     # http://localhost
```

## Version control (CLI only)

```bash
git checkout dev
git add . && git commit -m "..."
git push origin dev                 # Jenkins builds and pushes to the dev repo

git checkout master
git merge dev
git push origin master              # Jenkins pushes to the prod repo and deploys
```

## Jenkins

Job **DevOpsbuild** (freestyle):

- **Source code management**: Git `https://github.com/ShweJai/Guvi-Project1.git`, branches `*/dev` and `*/master`
- **Build trigger**: GitHub hook trigger for GITScm polling. GitHub webhook → `http://34.239.73.202:8080/github-webhook/`
- **Build step** (Execute shell):

```bash
export DOCKER_USER=nithishraja1611
bash build.sh
if [ "$GIT_BRANCH" = "origin/master" ]; then
  bash deploy.sh "$DOCKER_USER/prod:$BUILD_NUMBER"
fi
```

| Event | Result |
|---|---|
| Push to `dev` | Image built, pushed to `nithishraja1611/dev` (tags: build number, `latest`) |
| `dev` merged to `master` | Image built, pushed to `nithishraja1611/prod`, deployed on port 80 |

Docker Hub login: the `jenkins` user on the server is logged in to Docker Hub (`docker login`), so no password is stored in the job or in this repo.

## AWS

- EC2 `i-0af028a9128e27eeb`, Ubuntu 26.04, us-east-1, Elastic IP `34.239.73.202`, 2 GB swap
- Security group `launch-wizard-1`:

| Port | Source | Why |
|---|---|---|
| 80 | `0.0.0.0/0` | Anyone with the IP can open the app |
| 22 | admin IP `/32` only | Server login only from my IP |
| 8080 | admin IP + GitHub webhook ranges | Jenkins UI for me, webhooks from GitHub |
| 3001 | admin IP only | Uptime Kuma dashboard |

## Monitoring

Uptime Kuma (open source), running as a container on the server:

- HTTP monitor on `http://34.239.73.202` every 60 seconds
- Notification sent **only when the site goes down** (and when it recovers)

## Screenshots

See [`screenshots/`](screenshots/): Jenkins login, job configuration, execute shell step, EC2 console, security group, Docker Hub tags, deployed site, Uptime Kuma status.
