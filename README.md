# vLLM Chat Web App

A beautiful, modern chat interface for interacting with vLLM-powered Qwen model through your bot service.

## Features

✨ **Modern UI** - Clean, responsive ChatGPT-like interface  
🎨 **Beautiful Design** - Gradient backgrounds and smooth animations  
💬 **Real-time Chat** - Interactive conversation with typing indicators  
📱 **Responsive** - Works on desktop and mobile devices  
🔄 **Conversation History** - Maintains context across messages  
⚡ **Fast & Lightweight** - Pure HTML/CSS/JavaScript, no build required  

## Quick Start

### 1. Local Testing

Simply open `index.html` in your browser:

```bash
# Option 1: Direct file open
open index.html  # macOS
xdg-open index.html  # Linux
start index.html  # Windows

# Option 2: Serve with Python
python3 -m http.server 8080
# Then visit http://localhost:8080
```

### 2. Configure Bot Service URL

In the web app, update the **Bot Service URL** field to point to your bot service endpoint:

```
http://your-bot-service:port/chat
```

For example:
- Local: `http://localhost:8000/chat`
- Kubernetes: `http://bot-service.default.svc.cluster.local:8000/chat`
- External: `https://your-domain.com/api/chat`

### 3. Start Chatting!

Type your message and press Enter or click the send button.

## Deployment Options

### Option A: Deploy on Kubernetes (Same Cluster)

Since your vLLM and bot service are already in the cluster, you can deploy this web app there too:

```yaml
# k8s-deployment.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: vllm-chat-ui
data:
  index.html: |
    # (paste the content of index.html here)
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: vllm-chat-ui
spec:
  replicas: 2
  selector:
    matchLabels:
      app: vllm-chat-ui
  template:
    metadata:
      labels:
        app: vllm-chat-ui
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: html
          mountPath: /usr/share/nginx/html
      volumes:
      - name: html
        configMap:
          name: vllm-chat-ui
---
apiVersion: v1
kind: Service
metadata:
  name: vllm-chat-ui
spec:
  type: LoadBalancer
  selector:
    app: vllm-chat-ui
  ports:
  - port: 80
    targetPort: 80
```

Apply it:

```bash
kubectl apply -f k8s-deployment.yaml
kubectl get svc vllm-chat-ui  # Get the external IP
```

### Option B: Docker Deployment

Create a simple Dockerfile:

```dockerfile
FROM nginx:alpine
COPY index.html /usr/share/nginx/html/
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

Build and run:

```bash
docker build -t vllm-chat-ui .
docker run -d -p 8080:80 vllm-chat-ui
```

### Option C: Static Hosting

Upload `index.html` to any static hosting service:
- GitHub Pages
- Netlify
- Vercel
- AWS S3
- Google Cloud Storage

## Bot Service API Contract

Your bot service should accept POST requests with this format:

**Request:**
```json
{
  "message": "User's question here",
  "history": [
    {"role": "user", "content": "Previous message"},
    {"role": "assistant", "content": "Previous response"}
  ]
}
```

**Response:**
```json
{
  "response": "AI's response here"
}
```

Alternative response formats are also supported:
- `{"message": "..."}`
- `{"text": "..."}`

## CORS Configuration

If your bot service is on a different domain, you need to enable CORS:

**Python Flask Example:**
```python
from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)  # Enable CORS for all routes

@app.route('/chat', methods=['POST'])
def chat():
    data = request.json
    message = data.get('message')
    history = data.get('history', [])
    
    # Your vLLM logic here
    response = call_vllm(message, history)
    
    return jsonify({'response': response})
```

**Node.js Express Example:**
```javascript
const express = require('express');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

app.post('/chat', async (req, res) => {
    const { message, history } = req.body;
    
    // Your vLLM logic here
    const response = await callVLLM(message, history);
    
    res.json({ response });
});
```

## Customization

### Change Colors

Edit the CSS gradient colors in `index.html`:

```css
/* Main gradient */
background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);

/* You can change to any gradient you like */
background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
```

### Add Features

The app is built with vanilla JavaScript, making it easy to extend:

- Add file upload support
- Implement streaming responses
- Add voice input/output
- Save conversation history to localStorage
- Add user authentication

## Troubleshooting

### CORS Errors

If you see CORS errors in the browser console:
1. Add CORS headers to your bot service
2. Use a proxy server
3. Deploy the web app on the same domain as your bot service

### Connection Refused

Check:
1. Bot service URL is correct
2. Bot service is running and accessible
3. Network/firewall rules allow the connection
4. If in Kubernetes, use the correct service name

### No Response

Verify:
1. Bot service API format matches the expected contract
2. Check browser console for errors
3. Test bot service endpoint directly with curl:

```bash
curl -X POST http://your-bot-service:port/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "Hello", "history": []}'
```

## Architecture

```
┌─────────────┐         ┌──────────────┐         ┌─────────────┐
│   Browser   │ ───────>│ Bot Service  │ ───────>│    vLLM     │
│  (Web App)  │  HTTP   │   (Python)   │  HTTP   │   (Qwen)    │
└─────────────┘ <───────└──────────────┘ <───────└─────────────┘
                Response                  Response
```

## License

MIT License - Feel free to use and modify as needed.

## Support

For issues or questions:
1. Check the bot service logs
2. Check browser console for errors
3. Verify network connectivity
4. Test the bot service endpoint independently

---

Built with ❤️ for vLLM + Qwen deployment
