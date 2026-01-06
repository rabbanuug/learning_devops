<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gitleaks Security Report</title>
    <style>
        :root {
            --bg-primary: #0d1117;
            --bg-secondary: #161b22;
            --bg-tertiary: #21262d;
            --text-primary: #c9d1d9;
            --text-secondary: #8b949e;
            --border-color: #30363d;
            --accent-red: #f85149;
            --accent-orange: #d29922;
            --accent-blue: #58a6ff;
            --accent-green: #3fb950;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif;
            background: var(--bg-primary);
            color: var(--text-primary);
            line-height: 1.6;
            padding: 2rem;
        }
        .container { max-width: 1200px; margin: 0 auto; }
        header {
            background: linear-gradient(135deg, var(--accent-red) 0%, var(--accent-orange) 100%);
            padding: 2rem;
            border-radius: 12px;
            margin-bottom: 2rem;
            text-align: center;
        }
        header h1 { color: white; font-size: 2rem; margin-bottom: 0.5rem; }
        header p { color: rgba(255,255,255,0.9); }
        .summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            margin-bottom: 2rem;
        }
        .stat-card {
            background: var(--bg-secondary);
            border: 1px solid var(--border-color);
            border-radius: 8px;
            padding: 1.5rem;
            text-align: center;
        }
        .stat-card .number { font-size: 2.5rem; font-weight: bold; color: var(--accent-red); }
        .stat-card .label { color: var(--text-secondary); font-size: 0.9rem; }
        .finding {
            background: var(--bg-secondary);
            border: 1px solid var(--border-color);
            border-left: 4px solid var(--accent-red);
            border-radius: 8px;
            margin-bottom: 1rem;
            overflow: hidden;
        }
        .finding-header {
            background: var(--bg-tertiary);
            padding: 1rem 1.5rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 0.5rem;
        }
        .finding-header h3 { color: var(--accent-blue); font-size: 1rem; }
        .badge {
            background: var(--accent-red);
            color: white;
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
        }
        .finding-body { padding: 1.5rem; }
        .finding-body table { width: 100%; border-collapse: collapse; }
        .finding-body td { padding: 0.5rem 0; vertical-align: top; }
        .finding-body td:first-child {
            color: var(--text-secondary);
            width: 120px;
            font-weight: 500;
        }
        .secret-value {
            background: var(--bg-tertiary);
            padding: 0.5rem 1rem;
            border-radius: 4px;
            font-family: 'Fira Code', 'Consolas', monospace;
            font-size: 0.85rem;
            word-break: break-all;
            color: var(--accent-orange);
        }
        .file-path {
            color: var(--accent-green);
            font-family: monospace;
        }
        .no-findings {
            text-align: center;
            padding: 4rem 2rem;
            background: var(--bg-secondary);
            border-radius: 12px;
            border: 1px solid var(--border-color);
        }
        .no-findings h2 { color: var(--accent-green); margin-bottom: 1rem; }
        footer {
            text-align: center;
            padding: 2rem;
            color: var(--text-secondary);
            font-size: 0.85rem;
        }
    </style>
</head>
<body>
    <div class="container">
        <header>
            <h1>🔐 Gitleaks Security Report</h1>
            <p>Secret Detection Scan Results</p>
        </header>

        <div class="summary">
            <div class="stat-card">
                <div class="number">{{ len . }}</div>
                <div class="label">Secrets Found</div>
            </div>
        </div>

        {{ if . }}
        <div class="findings">
            {{ range . }}
            <div class="finding">
                <div class="finding-header">
                    <h3>{{ .RuleID }}</h3>
                    <span class="badge">SECRET</span>
                </div>
                <div class="finding-body">
                    <table>
                        <tr>
                            <td>File:</td>
                            <td><span class="file-path">{{ .File }}</span></td>
                        </tr>
                        <tr>
                            <td>Line:</td>
                            <td>{{ .StartLine }}{{ if ne .StartLine .EndLine }} - {{ .EndLine }}{{ end }}</td>
                        </tr>
                        <tr>
                            <td>Commit:</td>
                            <td><code>{{ .Commit }}</code></td>
                        </tr>
                        <tr>
                            <td>Author:</td>
                            <td>{{ .Author }} &lt;{{ .Email }}&gt;</td>
                        </tr>
                        <tr>
                            <td>Date:</td>
                            <td>{{ .Date }}</td>
                        </tr>
                        <tr>
                            <td>Match:</td>
                            <td><div class="secret-value">{{ .Match }}</div></td>
                        </tr>
                        {{ if .Secret }}
                        <tr>
                            <td>Secret:</td>
                            <td><div class="secret-value">{{ .Secret }}</div></td>
                        </tr>
                        {{ end }}
                    </table>
                </div>
            </div>
            {{ end }}
        </div>
        {{ else }}
        <div class="no-findings">
            <h2>✅ No Secrets Found</h2>
            <p>Great job! No hardcoded secrets were detected in the scanned files.</p>
        </div>
        {{ end }}

        <footer>
            <p>Generated by Gitleaks | Scan completed at {{ now }}</p>
        </footer>
    </div>
</body>
</html>
