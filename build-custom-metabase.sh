#!/usr/bin/env bash
set -e

VERSION="v0.60.2"
CUSTOM_TAG="m4ps.2"
IMAGE_NAME="m4ps-metabase:${VERSION}-${CUSTOM_TAG}"
TAR_NAME="m4ps-metabase-${VERSION}-${CUSTOM_TAG}.tar"
EXPORT_DIR="$HOME/metabase-image-custom"
WINDOWS_EXPORT_DIR="/mnt/e/Coding/metabase-builds"
TEST_CONTAINER="m4ps-metabase-test"

echo "======================================"
echo " M4PS Metabase Custom Build"
echo " Image: $IMAGE_NAME"
echo "======================================"

cd "$HOME/metabase-build/metabase"

echo ""
echo "1. Loading environment..."
source ./env.sh

echo ""
echo "2. Showing git changes..."
git status

echo ""
read -p "Have you saved your code changes and want to continue? (y/n): " confirm
if [[ "$confirm" != "y" ]]; then
  echo "Cancelled."
  exit 1
fi

echo ""
echo "3. Committing current changes..."
if [[ -n "$(git status --porcelain)" ]]; then
  git add .
  git commit -m "Update custom Metabase changes"
else
  echo "No git changes to commit."
fi

echo ""
echo "4. Cleaning old build..."
rm -rf target

echo ""
echo "5. Installing dependencies..."
bun install

echo ""
echo "6. Building Metabase JAR..."
./bin/build.sh 2>&1 | tee build.log

echo ""
echo "7. Checking JAR..."
if [[ ! -f target/uberjar/metabase.jar ]]; then
  echo "ERROR: metabase.jar not found."
  exit 1
fi

ls -lh target/uberjar/metabase.jar

echo ""
echo "8. Preparing Docker build folder..."
rm -rf "$EXPORT_DIR"
mkdir -p "$EXPORT_DIR"
cp target/uberjar/metabase.jar "$EXPORT_DIR/metabase.jar"

cat > "$EXPORT_DIR/Dockerfile" <<'EOF'
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY metabase.jar /app/metabase.jar

EXPOSE 3000

CMD ["java", "-jar", "/app/metabase.jar"]
EOF

echo ""
echo "9. Building Docker image..."
cd "$EXPORT_DIR"
docker build -t "$IMAGE_NAME" .

echo ""
echo "10. Testing Docker image..."
docker rm -f "$TEST_CONTAINER" 2>/dev/null || true

docker run -d \
  -p 3001:3000 \
  --name "$TEST_CONTAINER" \
  "$IMAGE_NAME"

echo ""
echo "Waiting 20 seconds before checking logs..."
sleep 20

docker logs "$TEST_CONTAINER" | tail -n 80

echo ""
echo "11. Saving Docker image as TAR..."
docker save "$IMAGE_NAME" -o "$EXPORT_DIR/$TAR_NAME"

echo ""
echo "12. Copying TAR to E drive..."
mkdir -p "$WINDOWS_EXPORT_DIR"
cp "$EXPORT_DIR/$TAR_NAME" "$WINDOWS_EXPORT_DIR/"

echo ""
echo "======================================"
echo " Build complete!"
echo " Image: $IMAGE_NAME"
echo " Local TAR: $EXPORT_DIR/$TAR_NAME"
echo " Windows TAR: $WINDOWS_EXPORT_DIR/$TAR_NAME"
echo " Test URL: http://localhost:3001"
echo "======================================"
