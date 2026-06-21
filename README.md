# Cecília Castro — Academic CV

This repository contains the source files for my public academic profile and curriculum vitae.

ORCID: https://orcid.org/0000-0001-9897-8186

## Contents

- `index.html`: main academic profile page.
- `pages/publications.html`: publication list generated from public ORCID metadata.
- `assets/`: CSS and image files used by the website.
- `scripts/update-orcid.ps1`: PowerShell script used to retrieve public ORCID metadata and regenerate the publication list.
- `data/`: structured data used to build or document the public CV page.
- `data/metaverse-review/`: archived supplementary files from a previous review project.

## Updating the publication list

The publication list is generated from the public ORCID record:

- ORCID: `0000-0001-9897-8186`

To update the publication data locally, run:

    .\scripts\update-orcid.ps1

Then check the generated page:

    Start-Process .\pages\publications.html

## Notes

This repository is intended as a public academic profile. Research data and article-specific supplementary material should normally be stored in separate, article-specific repositories.

## Copyright

CV content and personal academic information are © Cecília Castro. Reuse of the website source files is permitted with appropriate attribution.
