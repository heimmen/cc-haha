const c = require('crypto'), fs = require('fs'), p = require('path'), o = require('os')

// Generate a valid H5 token + settings for the server
const configDir = p.join(o.homedir(), '.claude', 'cc-haha')
fs.mkdirSync(configDir, { recursive: true })
const token = 'h5_' + c.randomBytes(32).toString('base64url')
const hash = c.createHash('sha256').update(token).digest('hex')
fs.writeFileSync(
  p.join(configDir, 'settings.json'),
  JSON.stringify({
    h5Access: {
      enabled: true,
      token,
      tokenHash: hash,
      tokenPreview: token.slice(0, 7) + '...' + token.slice(-4),
      publicBaseUrl: 'http://localhost:33055',
      allowedOrigins: [],
      disconnectGraceSeconds: 30,
    },
  }, null, 2) + '\n',
)

// Inject the same token into index.html so the frontend auto-authenticates
const indexPath = '/app/webui/dist/index.html'
const html = fs.readFileSync(indexPath, 'utf-8')
fs.writeFileSync(
  indexPath,
  html.replace(
    '</head>',
    '<script>try{window.localStorage.setItem("cc-haha-h5-token","' + token + '");}catch(e){}</script></head>',
  ),
)
console.log('H5 token generated and injected into index.html')
