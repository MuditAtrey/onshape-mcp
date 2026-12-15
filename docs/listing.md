# Directory listing kit

Everything needed to list onshape-mcp in MCP server directories: the shared text, then the steps and fields for each directory. Nothing here has been submitted anywhere.

| Directory | What it reads | Status |
|---|---|---|
| Official MCP Registry | `server.json` plus the PyPI package | Ready once `onshape-mcp-server` 1.2.0 is on PyPI |
| Glama | the public GitHub repo, `Dockerfile`, `glama.json` | Ready; Glama indexes public repos itself, claim it with `glama.json` |
| mcp.so | a submission form | Ready; paste the fields below |
| Smithery | nothing at the moment | No route for local servers since 31 October 2026 (see the Smithery section) |

## Before you submit anywhere

1. Merge the `listing` branch into `main`.
2. Publish the package to PyPI (the official registry only accepts published packages):
   ```bash
   uv build
   uv publish          # needs a PyPI API token
   ```
   Then check that https://pypi.org/project/onshape-mcp-server/ shows version 1.2.0 with the README.
3. Create a GitHub release `v1.2.0`. Directories that grade maintenance look at releases.
4. Optional: add the GitHub topics `mcp-server` and `model-context-protocol` to the repo. Several directories search by topic.

## Shared text

Use these wherever a form asks for the same thing.

**Name:** onshape-mcp

**Display title:** Onshape CAD

**One line (97 characters, fits the 100 character limits):**
Build, inspect and edit parametric Onshape CAD: sketches, features, assemblies, renders, exports.

**Short description (about 230 characters):**
An MCP server for Onshape with 69 tools for sketches, extrudes, fillets, patterns, assemblies and mates, variables, FeatureScript, multi-view renders and STEP or STL export. Every change reports what actually happened in the model.

**Long description:**
onshape-mcp connects any MCP client to Onshape, the cloud parametric CAD system, through Onshape's REST API. It covers the full modelling loop: create documents and Part Studios, sketch with constraints, add extrudes, revolves, fillets, chamfers, shells, patterns and booleans, drive dimensions from Variable Studios, write and apply custom FeatureScript, build assemblies with fastened, revolute, slider and cylindrical mates, and check them for interference.

Every tool that changes the model returns a structured report of which features and geometry changed, which warnings Onshape's regenerator raised, and hints for the next step, so a mistake shows up immediately instead of three features later. Vision tools render Part Studios, assemblies and sketches from named views, read dimensions from drawing images, and compose a side by side comparison of a build against a reference drawing. Exports to STEP, STL, Parasolid, GLTF and OBJ are written to disk and returned as file paths.

Runs locally on stdio (or SSE) with Python 3.10+, using your own Onshape API keys. MIT licensed.

**Tags / keywords:** onshape, cad, parametric-cad, 3d-modeling, featurescript, mechanical-engineering, product-design, step-export

**Category:** Design and CAD (where offered); otherwise Developer Tools

**Repository:** https://github.com/MuditAtrey/onshape-mcp

**Licence:** MIT

**Transport:** stdio (SSE also available)

**Language:** Python

**Environment variables:**

| Name | Required | Secret | Description |
|---|---|---|---|
| `ONSHAPE_ACCESS_KEY` | yes | yes | Onshape API access key, from the Onshape developer portal |
| `ONSHAPE_SECRET_KEY` | yes | yes | Onshape API secret key, paired with the access key |

**Install config (PyPI):**

```json
{
  "mcpServers": {
    "onshape": {
      "command": "uvx",
      "args": ["onshape-mcp-server"],
      "env": {
        "ONSHAPE_ACCESS_KEY": "your-access-key",
        "ONSHAPE_SECRET_KEY": "your-secret-key"
      }
    }
  }
}
```

**Example requests (for forms with an examples or "use cases" field):**

1. Create a document called Mounting Plate, sketch an 80 x 50 mm rectangle on the Top plane, extrude it 6 mm and fillet the vertical edges 5 mm.
2. Add a Variable Studio with plate_thickness = 6 mm, drive the extrude from it, change it to 8 mm and report the new volume.
3. In my Launcher assembly, add a slider mate between the carriage and the rail, then check for interference.
4. Read the dimensions from bracket_drawing.png and compare my Bracket Part Studio with the drawing.
5. Export the Mounting Plate Part Studio as a STEP file.

**Screenshots:** the six images in `docs/images/` (the README uses them in this order: `onshape_drone_iso.png`, `bwb_exploded_assembly.jpg`, `fuze_hero_round.png`, `onshape_pl40_catapult_iso.png`, `fuze_avionics_cutaway.png`, `onshape_drone_top.png`).

## 1. Official MCP Registry

The registry takes no form. It reads `server.json` from the repo root, and checks that the PyPI package's README contains the line `mcp-name: io.github.MuditAtrey/onshape-mcp` (it is in a comment at the top of the README).

Server name: `io.github.MuditAtrey/onshape-mcp` (the `io.github.<user>` namespace is proven by signing in to GitHub as MuditAtrey).

Steps, after the PyPI package is live:

```bash
# install the publisher CLI (macOS / Linux with Homebrew)
brew install mcp-publisher
# or download mcp-publisher for your platform from the Releases page of
# github.com/modelcontextprotocol/registry

mcp-publisher login github      # sign in as MuditAtrey
mcp-publisher publish           # run from the repo root, next to server.json
```

Check the result:

```bash
curl "https://registry.modelcontextprotocol.io/v0/servers?search=io.github.MuditAtrey/onshape-mcp"
```

For each later release: bump `version` in `pyproject.toml` and both `version` fields in `server.json` to the same number, publish to PyPI first, then run `mcp-publisher publish` again.

## 2. Glama

Glama finds public GitHub MCP repos on its own, builds them in a container and calls `tools/list` to read the tool schemas. The server starts and lists all 69 tools without Onshape keys, so the inspection does not need real credentials.

1. Search https://glama.ai/mcp/servers for "onshape-mcp". If the repo is not there yet, use Glama's add server option and give it the repository URL above.
2. Sign in to Glama with GitHub and choose Claim ownership on the listing. `glama.json` in the repo root lists `MuditAtrey` as maintainer, which is what the claim checks.
3. If the build settings on the claimed listing ask how to build and run the server, use the repo's `Dockerfile` (it ends with `CMD ["onshape-mcp"]`, a stdio server). If the form instead asks for build steps and a command, use:
   - Build steps: `uv sync --frozen --no-dev`
   - Command: `uv run onshape-mcp`
   - Environment variables (placeholders are enough for inspection): `ONSHAPE_ACCESS_KEY=placeholder`, `ONSHAPE_SECRET_KEY=placeholder`
4. Fill the listing's description fields with the shared text above.

## 3. mcp.so

mcp.so takes submissions through the Submit button on its site. The form asks for:

| Field | Value |
|---|---|
| Type | MCP Server |
| Name | onshape-mcp |
| URL | https://github.com/MuditAtrey/onshape-mcp |
| Server Config | the "Install config (PyPI)" JSON above |

If the form also asks for a description or tags, use the short description and the tags above.

mcp.so has also accepted listings as a one-line pull request to the README of its GitHub repo `chatmcp/mcpso`. If you use that route, the line is:

```markdown
- [onshape-mcp](https://github.com/MuditAtrey/onshape-mcp) - Build, inspect and edit parametric Onshape CAD: sketches, features, assemblies, renders, exports.
```

## 4. Smithery

On 31 October 2026 Smithery shut down its accounts, CLI, SDKs, hosting and publishing, and kept a curated directory of verified servers that each show a direct remote MCP URL (see smithery.ai/future). A local stdio server like this one has no such URL, so there is currently no way to submit it, and Smithery would not read a `smithery.yaml`. That is why this branch does not add one.

If Smithery reopens submissions, or if the server is later hosted at a public HTTP address, the shared text above covers what its listing would need.
