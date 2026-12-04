# Domain ERD exports

**Status: Proposed model; presentation assets only.** The complete diagram contains the same 23 relationships shown across the four smaller views in [the data model](../03-data-model.md#domain-erd).

- [PDF](domain-erd.pdf): download and open in a PDF viewer for zooming and panning.
- [SVG](domain-erd.svg): vector export that remains sharp when enlarged.
- [Mermaid source](domain-erd.mmd): editable full diagram.
- [Rendering configuration](mermaid-config.json): font and layout settings used for exports.

## Regeneration

Rendered with Mermaid CLI 11.17.1 and a local Chrome browser. Install the renderer in a temporary tooling directory; no application dependency or deployed service is needed. From the repository root, run:

~~~sh
mmdc -i specs/diagrams/domain-erd.mmd -o specs/diagrams/domain-erd.svg -c specs/diagrams/mermaid-config.json -w 3600 -H 2400
mmdc -i specs/diagrams/domain-erd.mmd -o specs/diagrams/domain-erd.pdf -c specs/diagrams/mermaid-config.json -w 3600 -H 2400 -f
~~~

If using an installed browser, pass a local Puppeteer configuration with the browser executable path using the renderer's -p option. Keep machine-specific paths outside the repository. When relationships change, update the complete source and corresponding smaller view, regenerate both exports, and compare the relationship sets before committing.
