#!/bin/bash
set -e

echo "🚀 vLLM Chat UI Deployment Script"
echo "=================================="
echo ""

# Function to display usage
usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -m, --method METHOD    Deployment method: k8s, docker, or local (default: k8s)"
    echo "  -n, --namespace NS     Kubernetes namespace (default: default)"
    echo "  -p, --port PORT        Port for local/docker deployment (default: 8080)"
    echo "  -h, --help            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 --method k8s"
    echo "  $0 --method docker --port 8080"
    echo "  $0 --method local --port 3000"
    exit 1
}

# Default values
METHOD="k8s"
NAMESPACE="default"
PORT="8080"

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -m|--method)
            METHOD="$2"
            shift 2
            ;;
        -n|--namespace)
            NAMESPACE="$2"
            shift 2
            ;;
        -p|--port)
            PORT="$2"
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

# Validate method
if [[ ! "$METHOD" =~ ^(k8s|docker|local)$ ]]; then
    echo "❌ Error: Invalid method. Use 'k8s', 'docker', or 'local'"
    exit 1
fi

echo "📋 Configuration:"
echo "   Method: $METHOD"
echo "   Namespace: $NAMESPACE"
echo "   Port: $PORT"
echo ""

case $METHOD in
    k8s)
        echo "🔄 Deploying to Kubernetes..."
        
        # Create ConfigMap from index.html
        echo "   Creating ConfigMap..."
        kubectl create configmap vllm-chat-ui-html \
            --from-file=index.html \
            --namespace=$NAMESPACE \
            --dry-run=client -o yaml | kubectl apply -f -
        
        # Apply Kubernetes manifests
        echo "   Applying deployment..."
        kubectl apply -f k8s-deployment.yaml --namespace=$NAMESPACE
        
        # Wait for deployment
        echo "   Waiting for deployment to be ready..."
        kubectl rollout status deployment/vllm-chat-ui --namespace=$NAMESPACE --timeout=120s
        
        # Get service info
        echo ""
        echo "✅ Deployment successful!"
        echo ""
        echo "📊 Service Information:"
        kubectl get service vllm-chat-ui --namespace=$NAMESPACE
        
        echo ""
        echo "🌐 Access the app:"
        EXTERNAL_IP=$(kubectl get service vllm-chat-ui --namespace=$NAMESPACE -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || echo "pending")
        
        if [ "$EXTERNAL_IP" != "pending" ] && [ -n "$EXTERNAL_IP" ]; then
            echo "   http://$EXTERNAL_IP"
        else
            echo "   Waiting for LoadBalancer IP assignment..."
            echo "   Run: kubectl get svc vllm-chat-ui -n $NAMESPACE --watch"
        fi
        
        echo ""
        echo "🔍 To view logs:"
        echo "   kubectl logs -f deployment/vllm-chat-ui -n $NAMESPACE"
        ;;
        
    docker)
        echo "🐳 Deploying with Docker..."
        
        # Build Docker image
        echo "   Building Docker image..."
        docker build -t vllm-chat-ui:latest .
        
        # Stop and remove existing container if it exists
        echo "   Cleaning up existing container..."
        docker stop vllm-chat-ui 2>/dev/null || true
        docker rm vllm-chat-ui 2>/dev/null || true
        
        # Run container
        echo "   Starting container..."
        docker run -d \
            --name vllm-chat-ui \
            -p $PORT:80 \
            --restart unless-stopped \
            vllm-chat-ui:latest
        
        echo ""
        echo "✅ Deployment successful!"
        echo ""
        echo "🌐 Access the app at:"
        echo "   http://localhost:$PORT"
        echo ""
        echo "🔍 To view logs:"
        echo "   docker logs -f vllm-chat-ui"
        echo ""
        echo "🛑 To stop:"
        echo "   docker stop vllm-chat-ui"
        ;;
        
    local)
        echo "💻 Starting local development server..."
        
        if command -v python3 &> /dev/null; then
            echo "   Using Python HTTP server..."
            echo ""
            echo "✅ Server starting!"
            echo ""
            echo "🌐 Access the app at:"
            echo "   http://localhost:$PORT"
            echo ""
            echo "Press Ctrl+C to stop the server"
            python3 -m http.server $PORT
        elif command -v python &> /dev/null; then
            echo "   Using Python HTTP server..."
            echo ""
            echo "✅ Server starting!"
            echo ""
            echo "🌐 Access the app at:"
            echo "   http://localhost:$PORT"
            echo ""
            echo "Press Ctrl+C to stop the server"
            python -m http.server $PORT
        else
            echo "❌ Error: Python not found. Please install Python or use docker/k8s method."
            exit 1
        fi
        ;;
esac

echo ""
echo "📝 Remember to configure the Bot Service URL in the web interface!"
