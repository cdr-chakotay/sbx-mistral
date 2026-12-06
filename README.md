<!--
Project: sbx-mistral
File: README.md
Author: Florian Künzig
License: MIT
-->

# sbx-mistral - Mistral Vibe CLI Sandbox Kit for Docker Sandboxes (SBX)

`sbx-mistral` is a sandbox kit for Docker Sandboxes that runs the Mistral Vibe CLI isolated from your host.

The kit launches with the auto-approve approval policy by default: Vibe runs every tool call without asking, so you get zero prompts. Your host stays protected by the sandbox either way. Press Shift+Tab in an interactive session to cycle policies, including smart-approve, which sanity-checks each tool call and only auto-runs the safe ones, and ask, when you want Vibe to check with you before every call.

The kit does not pin the CLI version. The image runs Mistral's [official install script](https://mistral.ai/vibe/install.sh), so a fresh build installs the newest available Vibe release.

`sbx` caches the built image and reuses it while the source is unchanged, so re-creating a sandbox alone does not refresh the CLI. A new CLI arrives once the cached build is gone (unused kit builds are eligible for automatic cleanup after about seven days) or after you clear the cache. To do that on demand, run `sbx kit builder rm` (experimental): it removes the shared builder sandbox and with it the build cache of every kit built from source, and the next `sbx run` rebuilds this kit from source.

## Before You Start

### Setup Docker SBX

- Install the Docker Sandboxes CLI (`sbx`) — see the [install guide](https://docs.docker.com/ai/sandboxes/install/):
  - macOS: `brew install docker/tap/sbx`
  - Windows: `winget install -h Docker.sbx`
  - See [Docker Sandboxes](https://www.docker.com/products/docker-sandboxes/) for more

Note: Docker Desktop is not required to use sandboxes. Kits in spec v3 (like this one) require `sbx` 0.45.0 or later.

### Add Your Mistral API Key

1. Create a Mistral API key: in the Vibe web app ([chat.mistral.ai](https://chat.mistral.ai)), create a key under **Code > Vibe CLI**. Alternatively, use the **API Keys** section of the [Mistral AI Console](https://console.mistral.ai/).
2. Store the key in your system's keychain by running the command below and entering it when prompted. This way your container never sees the API key: a proxy running on your machine inserts it into the agent's requests.
   ```bash
   sbx secret set mistral
   ```

## Local Mode

The examples assume you just downloaded the kit to `~/Downloads/sbx-mistral`. It works from any location; the paths are just examples.

You can start a sandbox from any directory on your computer. By default, the sandbox is scoped to your current working directory.

Say you want to edit the project `project_awesome` located under `~/code/project_awesome`.

```bash
cd ~/code/project_awesome  # switch to your project folder

# Run the local kit; your current directory is mounted as the workspace.
# sbx builds the kit from source on demand — no registry publish needed.
sbx run ~/Downloads/sbx-mistral
```

You can give it a custom name:

```bash
sbx run --name myVibeSandbox ~/Downloads/sbx-mistral
```

You can also scope it to a directory other than your current working directory:

```bash
sbx run --name myVibeSandbox ~/Downloads/sbx-mistral ~/other/dir/scope
```

If you are working on a Git project, you can use [clone](https://docs.docker.com/ai/sandboxes/usage/#clone-mode) mode to prevent the sandbox from altering your main project (clone mode requires the workspace to be a Git repository). However, **this is optional**. After changing your code, you can [fetch it from the sandbox](https://docs.docker.com/ai/sandboxes/usage/#clone-mode) like a Git remote.

```bash
sbx run --clone --name myVibeSandbox ~/Downloads/sbx-mistral ~/code/project_awesome
```

To validate the kit locally in a dev workflow without starting a sandbox, run a local Docker build. Building the `sbx-mistral.yaml` descriptor also builds the image from `sbx-mistral.dockerfile`, so both files are checked. This needs Docker Desktop or Docker Engine with Buildx on the host.

```bash
cd ~/Downloads/sbx-mistral
docker buildx build . -f sbx-mistral.yaml --output type=cacheonly
```

## Remote Mode (from GitHub)

You can also point `sbx` straight at the GitHub repository instead of a local checkout. `sbx` builds everything on demand, just like a local directory. It works identically to the local approach; you just reference a GitHub URL.

```bash
# Run from the GitHub repository
sbx run "git+https://github.com/cdr-chakotay/sbx-mistral.git" ~/directory/you/want
```

**Kit source allowlist:** sbx only installs kits from publishers in the `kit.allowedSources` setting (default: `docker.io/` only), so the GitHub source above must be allowed first:

```bash
# Check what you have first.
sbx settings get kit.allowedSources

# The value replaces the whole list — keep the existing prefixes in it.
sbx settings set kit.allowedSources '["docker.io/","github.com/cdr-chakotay/"]'
sbx run "git+https://github.com/cdr-chakotay/sbx-mistral.git" ~/directory/you/want
```

To restore the defaults when you no longer need this repo you can run: 
`sbx settings unset kit.allowedSources`
Be aware, that this unsets all manual settings.

## Automate and Reuse Sessions

You can run Vibe headlessly. The `--` separator marks where sbx's options end: everything after it is passed to Vibe, appended to the sandbox's launch command. With `-p`, Vibe runs headless and exits; with `--resume` or `--continue`, it reopens a session in the interactive UI.

Because the kit launches Vibe with auto-approve, headless runs are fully unattended out of the box: no approval prompt ever blocks the run.

**One-shot prompt** — run a task headlessly:

```bash
sbx run --name myVibeSandbox ~/Downloads/sbx-mistral -- -p "run the tests and fix what fails"
```

**Resume** — pick up a specific previous session by ID (as shown in Vibe's UI):

```bash
sbx run --name myVibeSandbox -- --resume <session-id>
```

**Continue** — continue the most recent session in the sandbox:

```bash
sbx run --name myVibeSandbox -- --continue
```

The resume and continue examples reattach to the existing sandbox by name, so they do not repeat the kit path.

**Detach Mode** — a pipeline has no terminal to answer sbx's prompts, and sbx refuses a non-interactive run without `--detach`. Pass `--detach` to start the sandbox, print its ID, and return. The detached run's output is not streamed to your host. It can be inspected inside the sandbox.

```bash
sbx run --detach --name myVibeSandbox ~/Downloads/sbx-mistral -- -p "run the tests and fix what fails"

sbx exec -it myVibeSandbox bash
```

## Troubleshooting

**No API key?**
Make sure you set your API key as shown in the setup instructions.

**Network issues?**
The sandbox can connect to:

- Mistral AI servers (`*.mistral.ai`)

Investigate what is failing:

```bash
sbx policy log
```

Need more domains? Allow them for the sandbox:

```bash
sbx policy allow network --sandbox myVibeSandbox "example.com"
```

**Clean up**

Remove a sandbox by name:
```bash
sbx stop myVibeSandbox
sbx rm myVibeSandbox
```

List all sandboxes:

```bash
sbx ls
```

## Additional Resources

- [Blog post by Andrew Lock](https://andrewlock.net/running-ai-agents-safely-in-a-microvm-using-docker-sandbox/) - how Docker Sandboxes isolate AI agents in a microVM
- [Mistral Vibe CLI](https://docs.mistral.ai/vibe/code/cli/work-with-cli) - Vibe CLI documentation
- [Mistral AI Console](https://console.mistral.ai/) - get an API key
- [Docker Sandboxes docs](https://docs.docker.com/ai/sandboxes/) - official Docker SBX docs
- [Run Mistral Vibe in a Docker Sandbox](https://docs.docker.com/learn/content/mistral-vibe-sandbox/) - the Docker Learn walkthrough of a v3 Vibe kit; it pins the CLI release, unlike this kit
- [sbx run CLI reference](https://docs.docker.com/reference/cli/sbx/run/) - current `sbx run` syntax (the kit is the first positional argument)
- [Install Docker Sandboxes](https://docs.docker.com/ai/sandboxes/install/) - official sbx install for macOS, Windows, and Linux
- [Docker Sandboxes quickstart guide](https://github.com/dockersamples/sbx-quickstart) - quickstart guide by Docker

## Disclaimer

This is a best-effort approach, and sandboxing may not be fully effective. Users are required to assess the software's risks themselves.
Note: This kit starts the Mistral Vibe CLI with the auto-approve approval policy. See the [approval policies](https://docs.mistral.ai/vibe/code/safety-approvals-permissions#approval-policies) for details.
