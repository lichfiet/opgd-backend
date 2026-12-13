#!/bin/bash
set -e

echo "🚀 Deploying OPGD Mail & Manifest API to Lambda"
echo ""

# Check if function name is provided
FUNCTION_NAME="${1:-opgd-mail-manifest-api-prod}"

echo "📦 Creating deployment package..."

# Create temporary package directory
rm -rf package deployment.zip
mkdir -p package

# Install dependencies
echo "📥 Installing dependencies..."
# Lambda runs python3.11 on x86_64 Linux. Install wheels built for that target, not for
# whatever Python this machine has, or compiled packages (Pillow, pydantic-core) fail to import.
# (pyenv users: PYENV_VERSION=opgd-backend ./deploy.sh)
PYTHON="${PYTHON:-python3.11}"
"$PYTHON" -m pip install -r requirements.txt -t package/ --quiet \
  --platform manylinux2014_x86_64 --implementation cp --python-version 3.11 \
  --only-binary=:all: --upgrade

# Copy application code
echo "📋 Copying application code..."
cp -r routes shared security entrypoint.py package/
find package -name "__pycache__" -type d -prune -exec rm -rf {} +

# Create zip file
echo "🗜️  Creating zip archive..."
cd package
zip -r ../deployment.zip . -q
cd ..

# Get zip file size
SIZE=$(du -h deployment.zip | cut -f1)
echo "✅ Package created: deployment.zip ($SIZE)"

# Deploy to Lambda
echo ""
echo "☁️  Uploading to Lambda function: $FUNCTION_NAME"
aws lambda update-function-code \
  --function-name "$FUNCTION_NAME" \
  --zip-file fileb://deployment.zip \
  --output json | jq -r '"✅ Deployed version: " + .Version + " (updated: " + .LastModified + ")"'

# Clean up
echo ""
echo "🧹 Cleaning up..."
rm -rf package

echo ""
echo "✨ Deployment complete!"
echo ""
echo "Test your API:"
echo "aws lambda invoke --function-name $FUNCTION_NAME --payload '{\"rawPath\":\"/health\",\"requestContext\":{\"http\":{\"method\":\"GET\"}}}' response.json && cat response.json"
