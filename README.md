# onshape-mcp

<!-- mcp-name: io.github.MuditAtrey/onshape-mcp -->

A [Model Context Protocol](https://modelcontextprotocol.io) server that lets Gemini and other AI agents build, inspect and edit parametric CAD in [Onshape](https://www.onshape.com): sketches, extrudes, fillets, patterns, assemblies and mates, variables, and custom FeatureScript.

Every tool that changes the model returns a structured report of what actually changed, which warnings Onshape's regenerator raised, and hints for the next step, so an agent can check its own work instead of assuming a call succeeded.

> Started as a fork of [hedless/onshape-mcp](https://github.com/hedless/onshape-mcp) (MIT). The REST client, HMAC auth and first feature builders come from upstream; see [NOTICE](NOTICE) for what was added in this fork.

## What it can do (69 tools)

| Area | Examples |
|---|---|
| Documents | create, search, summarise, list Part Studios and elements |
| Sketches | lines, arcs, circles, rectangles, rounded rectangles, constraints, edit and inspect existing sketches |
| Features | extrude, revolve, fillet, chamfer, shell, thicken, boolean, linear and circular patterns, offset planes |
| Parametrics | Variable Studios, read and set variables, update or delete features by name |
| FeatureScript | evaluate FeatureScript, write and apply custom features |
| Assemblies | add instances, fastened, revolute, slider and cylindrical mates, positioning, interference checks |
| Analysis | mass properties, bounding boxes, measurements, entity discovery with face coordinate systems |
| Vision | render Part Studios, assemblies and sketches from several views; crop and load images; extract dimensions from drawings; compare a build against a reference |
| Export | Part Studio and assembly export (e.g. STEP, STL) |

## Showcase: Engineering Parts & Assemblies

The server is built to drive real-world, high-fidelity mechanical and aerospace geometry in Onshape:

<p align="center">
  <img src="https://raw.githubusercontent.com/MuditAtrey/onshape-mcp/main/docs/images/onshape_drone_iso.png" width="48%" alt="Onshape Parametric CAD PartStudio Viewport" />
  <img src="https://raw.githubusercontent.com/MuditAtrey/onshape-mcp/main/docs/images/bwb_exploded_assembly.jpg" width="48%" alt="Exploded Parametric Multi-Body Assembly" />
</p>
<p align="center">
  <em>Left: BWB UAV airframe with parametric aerofoil lofts and control surfaces in Onshape PartStudio.<br/>Right: Exploded multi-body internal structural assembly (ribs, spars, and skin).</em>
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/MuditAtrey/onshape-mcp/main/docs/images/fuze_hero_round.png" width="48%" alt="155mm Artillery Round with Precision Guidance Kit" />
  <img src="https://raw.githubusercontent.com/MuditAtrey/onshape-mcp/main/docs/images/onshape_pl40_catapult_iso.png" width="48%" alt="Pneumatic Launch Rail Assembly" />
</p>
<p align="center">
  <em>Left: 155mm artillery precision guidance kit (PGK) assembly with despun collar and titanium canards.<br/>Right: Pneumatic catapult launcher assembly with slider and revolute mates.</em>
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/MuditAtrey/onshape-mcp/main/docs/images/fuze_avionics_cutaway.png" width="48%" alt="Internal Avionics & Mechanical Cutaway" />
  <img src="https://raw.githubusercontent.com/MuditAtrey/onshape-mcp/main/docs/images/onshape_drone_top.png" width="48%" alt="Onshape Planform Top View" />
</p>
<p align="center">
  <em>Left: Internal avionics, slip ring, and mechanical steering head cutaway.<br/>Right: Top-down planform aerodynamic geometry and chord distribution.</em>
</p>

## Quick start

You need an Onshape account and an API key pair from the [Onshape developer portal](https://dev-portal.onshape.com/keys), plus Python 3.10 or newer and [uv](https://docs.astral.sh/uv/).

### Option 1: run from PyPI

The package is `onshape-mcp-server`. Add this to your MCP client's config and put your own keys in place of the placeholders:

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

### Option 2: run from a clone

```bash
git clone https://github.com/MuditAtrey/onshape-mcp
cd onshape-mcp
cp .env.example .env   # then put your Onshape keys in .env
uv sync
uv run onshape-mcp     # starts the server on stdio; stop it with Ctrl+C
```

The server reads `.env` from the repository folder, wherever it is started from. MCP clients usually start servers from a different working directory, so point uv at the clone with `--directory` and an absolute path (see [`mcp_config.json`](mcp_config.json)):

```json
{
  "mcpServers": {
    "onshape": {
      "command": "uv",
      "args": ["--directory", "/absolute/path/to/onshape-mcp", "run", "onshape-mcp"]
    }
  }
}
```

Keys set in the client's `env` block take priority over `.env`. Only add an `env` block with real values: some clients pass text such as `${ONSHAPE_ACCESS_KEY}` through literally, and that literal string would then replace the key in `.env`.

### Notes

- `ONSHAPE_API_KEY` and `ONSHAPE_API_SECRET` are accepted as alternative names for the two keys.
- `extract_drawing_dimensions` reads drawings with the Tesseract OCR program, which is installed separately (`sudo apt install tesseract-ocr` or `brew install tesseract`). Every other tool works without it.
- For clients that connect over HTTP instead of stdio, `uv run onshape-mcp --sse --port 3000` serves the legacy SSE transport at `http://127.0.0.1:3000/sse`.
- The server starts and lists its tools without keys; calls that reach Onshape need them.

## What you can do with it

Five example requests and what each one produces. Every tool that changes the model reports which features and geometry actually changed and whether Onshape raised a regeneration warning, so you can see each step land.

1. **Build a part from a description.** "Create a document called Mounting Plate. Sketch an 80 x 50 mm rectangle on the Top plane, extrude it 6 mm, and fillet the four vertical edges with a 5 mm radius." You get a new Onshape document with a sketch, an extrude and a fillet in the feature tree, plus iso, top, front and right renders of the finished plate.
2. **Make a design parametric.** "Add a Variable Studio to the Mounting Plate document with plate_thickness = 6 mm, drive the extrude depth from #plate_thickness, then change it to 8 mm and tell me how the volume changed." You get a Variable Studio, an extrude that follows the variable, and the volume before and after the change from Onshape's mass properties.
3. **Assemble and check for clashes.** "In my Launcher assembly, add a slider mate between the carriage and the rail, then check the assembly for interference." You get the new mate in the assembly's feature list and a report of which parts overlap and by how much.
4. **Check a model against a drawing.** "Read the dimensions from bracket_drawing.png, then compare my Bracket Part Studio with that drawing." You get every numeric callout the OCR pass found (lengths, radii, diameters, threads, angles) and a single image with the drawing on top and four views of your model underneath, lined up at the same scale.
5. **Export for manufacturing.** "Export the Mounting Plate Part Studio as a STEP file." The server waits for Onshape to finish the translation, saves the file under `/tmp/onshape-mcp-exports/` and returns its path and size. STL, Parasolid, GLTF and OBJ work the same way.

## Agent harness and benchmark

[`tools/`](tools/) contains agent loops that run design briefs end to end and export STEP files.

[RESEARCH.md](RESEARCH.md) reports a benchmark of an agent using these tools on real engineering parts, graded against reference STEP files on volume, bounding box, topology, Boolean IoU and Chamfer distance. The main finding: the agent **executes CAD reliably but does not yet read engineering drawings reliably**. With a human-written spec it scored 1.000 on the simpler set; with a spec it extracted from the drawing itself, 0.533.

## Tests

```bash
uv run --extra dev pytest
```

698 tests, all passing as of November 2026. They mock the Onshape API, so no account or keys are needed.

## Project layout

```
onshape_mcp/
  server.py      MCP server and tool definitions
  api/           Onshape REST client, documents, Part Studios, assemblies, rendering, FeatureScript
  builders/      feature payload builders (sketch, extrude, fillet, mate, ...)
  analysis/      face coordinate systems, interference, positioning
tools/           agent loops for running design briefs
tests/           unit tests (mocked API)
knowledge_base/  workflow notes for agents
```

## License

MIT. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
