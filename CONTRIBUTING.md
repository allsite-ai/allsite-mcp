# Improve this guide

> **Dev pilot only.** Allsite MCP is not yet in production.

Open a focused pull request under the [MIT licence](LICENSE) or send feedback to [Allsite support](mailto:support@allsite.ai). Include the client, extension version, expected result and minimal synthetic example. Use [private reporting](SECURITY.md) for vulnerabilities. Remove account identifiers, customer details, secrets and drawing paths. Label pilot-only features. Describe what you checked and any remaining limitations.

## Refresh the catalogue

Use Node.js 22+ from the repository root. Export a complete, authorised Civil API pilot `tools/list` response outside this checkout. Combine pages into one array of tool objects. Keep raw responses private.

```sh
node scripts/catalog.mjs <hosted.json> <desktop.json> <headless.json>
```

Replace the bracketed arguments with actual file paths. Omit the last two arguments to query installed Windows servers over stdio. The script sends only initialization and tool discovery requests. Run with a supported headless setup and the matching `HeadlessWorkers__RunnerDll` from the plugin launcher. Set `ALLSITE_HEADLESS_CHANNEL=dev` only for an approved Dev headless pilot. The current catalogue uses that pilot for headless and the standard desktop relay. An empty list stops generation.

Review the diff in [tools.md](docs/tools.md) for private examples, flags, truncated descriptions and release scope. Verify links, parse the sample configs and follow the [skill sync notes](skills/README.md). Never run tenant changes as a documentation test.
