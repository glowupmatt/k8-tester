const express = require('express');
const os = require('os');

const app = express();
const PORT = process.env.PORT || 8080;

app.get('/', (req, res) => {
  const data = {
    message: 'Hello from Kubernetes Test App!',
    hostname: os.hostname(),
    platform: os.platform(),
    nodeVersion: process.version,
    timestamp: new Date().toISOString(),
    uptime: process.uptime()
  };

  res.send(`
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>K8s Test App</title>
      <style>
        * {
          margin: 0;
          padding: 0;
          box-sizing: border-box;
        }
        body {
          font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          min-height: 100vh;
          display: flex;
          align-items: center;
          justify-content: center;
          padding: 20px;
        }
        .container {
          background: white;
          border-radius: 20px;
          box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
          padding: 40px;
          max-width: 600px;
          width: 100%;
        }
        h1 {
          color: #667eea;
          font-size: 2.5em;
          margin-bottom: 10px;
          text-align: center;
        }
        .subtitle {
          text-align: center;
          color: #666;
          margin-bottom: 30px;
          font-size: 1.1em;
        }
        .info-grid {
          display: grid;
          gap: 15px;
          margin-top: 30px;
        }
        .info-item {
          background: #f8f9fa;
          padding: 20px;
          border-radius: 10px;
          border-left: 4px solid #667eea;
        }
        .info-label {
          font-weight: 600;
          color: #333;
          font-size: 0.9em;
          text-transform: uppercase;
          letter-spacing: 1px;
          margin-bottom: 5px;
        }
        .info-value {
          color: #555;
          font-size: 1.1em;
          font-family: 'Courier New', monospace;
          word-break: break-all;
        }
        .status {
          display: inline-flex;
          align-items: center;
          gap: 8px;
        }
        .status-dot {
          width: 12px;
          height: 12px;
          background: #10b981;
          border-radius: 50%;
          animation: pulse 2s infinite;
        }
        @keyframes pulse {
          0%, 100% { opacity: 1; }
          50% { opacity: 0.5; }
        }
        .footer {
          text-align: center;
          margin-top: 30px;
          color: #999;
          font-size: 0.9em;
        }
        .refresh-btn {
          background: #667eea;
          color: white;
          border: none;
          padding: 12px 30px;
          border-radius: 8px;
          font-size: 1em;
          cursor: pointer;
          margin-top: 20px;
          width: 100%;
          transition: background 0.3s;
        }
        .refresh-btn:hover {
          background: #5568d3;
        }
      </style>
    </head>
    <body>
      <div class="container">
        <h1>🚀 K8s Test App</h1>
        <p class="subtitle">Running on Google Kubernetes Engine</p>

        <div class="info-grid">
          <div class="info-item">
            <div class="info-label">Status</div>
            <div class="info-value">
              <span class="status">
                <span class="status-dot"></span>
                Running
              </span>
            </div>
          </div>

          <div class="info-item">
            <div class="info-label">Pod Hostname</div>
            <div class="info-value">${data.hostname}</div>
          </div>

          <div class="info-item">
            <div class="info-label">Platform</div>
            <div class="info-value">${data.platform}</div>
          </div>

          <div class="info-item">
            <div class="info-label">Node Version</div>
            <div class="info-value">${data.nodeVersion}</div>
          </div>

          <div class="info-item">
            <div class="info-label">Uptime</div>
            <div class="info-value">${Math.floor(data.uptime)} seconds</div>
          </div>

          <div class="info-item">
            <div class="info-label">Timestamp</div>
            <div class="info-value">${data.timestamp}</div>
          </div>
        </div>

        <button class="refresh-btn" onclick="location.reload()">🔄 Refresh</button>

        <div class="footer">
          Kubernetes Test Application • GKE Deployment
        </div>
      </div>
    </body>
    </html>
  `);
});

// API endpoint for JSON response
app.get('/api', (req, res) => {
  const word = "fdsafdsaf";
  const analysis = {
    reversed: '',
    charCounts: {},
    vowels: 0,
    consonants: 0
  };

  // Reverse the word and count characters
  for (let i = 0; i < word.length; i++) {
    const char = word[i].toLowerCase();

    // Build reversed string
    analysis.reversed = char + analysis.reversed;

    // Count each character occurrence
    analysis.charCounts[char] = (analysis.charCounts[char] || 0) + 1;

    // Count vowels vs consonants
    if (['a', 'e', 'i', 'o', 'u'].includes(char)) {
      analysis.vowels++;
    } else {
      analysis.consonants++;
    }
  }

  console.log("Word analysis:", analysis);

  res.json({
    message: 'Hello from Kubernetes Test App!',
    hostname: os.hostname(),
    platform: os.platform(),
    nodeVersion: process.version,
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    wordAnalysis: analysis
  });
});

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy' });
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
  console.log(`Hostname: ${os.hostname()}`);
});
