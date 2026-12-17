#!/bin/bash
# Creates docs/manuscript/manuscript_pci.pdf = manuscript.pdf + flattened PCI TOP checklist
qpdf --generate-appearances --flatten-annotations=all \
  manuscript/PCI-Psych_TOP_Checklist_2025-05-20.pdf /tmp/checklist_flat.pdf
qpdf --empty --pages \
  docs/manuscript/manuscript.pdf /tmp/checklist_flat.pdf \
  -- docs/manuscript/manuscript_pci.pdf
echo "Created docs/manuscript/manuscript_pci.pdf"