# blobs

Binary artifacts and large assets for DEEPSEEK_V4CODY. Do not commit model weights or secrets here.

## Intended contents

| Path | Purpose |
|------|---------|
| `models/` | Model card metadata, checksums, and download manifests (not the weights themselves) |
| `configs/` | Serialized runtime configs exported from local dev |
| `prompts/` | Versioned system prompts and tool schemas |

## Storage

Store large files in Azure Blob Storage or a model registry. Reference them from manifests using URLs or OCI image tags.

## Local development

```powershell
# Example layout after pulling artifacts locally (gitignored)
blobs/models/deepseek-v4/manifest.json
blobs/configs/inference.json
```

Add local artifact paths to `.gitignore` when populated.
