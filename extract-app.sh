#!/bin/bash

# =============================================================================
# MasterSites App Extraction Script
# =============================================================================
# Extracts an app from the monorepo into a standalone Next.js project
#
# Usage: ./extract-app.sh <app-name>
# Example: ./extract-app.sh gut-health-deep-dive
#
# This script will:
# 1. Copy the app from infobank/apps/<app-name> to extracted-apps/<app-name>
# 2. Inline shared UI components (@infobank/ui → @/components/ui)
# 3. Inline shared feedback components (@infobank/feedback → @/components/feedback)
# 4. Inline database utilities if used (@infobank/database → @/lib/database)
# 5. Inline AI utilities if used (@infobank/ai → @/lib/ai)
# 6. Update package.json with required dependencies
# 7. Update config files (next.config.js, tailwind.config.ts)
# 8. Rewrite all imports to use local paths
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MONOREPO_DIR="$SCRIPT_DIR/infobank"
EXTRACTED_DIR="$SCRIPT_DIR/extracted-apps"
PACKAGES_DIR="$MONOREPO_DIR/packages"

# =============================================================================
# Helper Functions
# =============================================================================

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# =============================================================================
# Validation
# =============================================================================

if [ -z "$1" ]; then
    log_error "Please provide an app name"
    echo ""
    echo "Usage: ./extract-app.sh <app-name>"
    echo ""
    echo "Available apps:"
    ls -1 "$MONOREPO_DIR/apps" 2>/dev/null | sed 's/^/  - /'
    exit 1
fi

APP_NAME="$1"
SOURCE_APP="$MONOREPO_DIR/apps/$APP_NAME"
TARGET_APP="$EXTRACTED_DIR/$APP_NAME"

if [ ! -d "$SOURCE_APP" ]; then
    log_error "App '$APP_NAME' not found in $MONOREPO_DIR/apps/"
    echo ""
    echo "Available apps:"
    ls -1 "$MONOREPO_DIR/apps" 2>/dev/null | sed 's/^/  - /'
    exit 1
fi

if [ -d "$TARGET_APP" ]; then
    log_warn "Target directory already exists: $TARGET_APP"
    read -p "Do you want to overwrite it? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_info "Extraction cancelled"
        exit 0
    fi
    # rm -rf "$TARGET_APP" - Skipping deletion due to permission issues, rsync will overwrite
fi

# =============================================================================
# Step 1: Copy the app
# =============================================================================

log_info "Copying $APP_NAME to extracted-apps/"
mkdir -p "$EXTRACTED_DIR"
# Use rsync to exclude node_modules, .next, .DS_Store
rsync -av --exclude 'node_modules' --exclude '.next' --exclude '.DS_Store' --exclude '.git' "$SOURCE_APP/" "$TARGET_APP/"
log_success "App copied to $TARGET_APP"

# =============================================================================
# Step 2: Copy shared UI components
# =============================================================================

log_info "Copying shared UI components..."
mkdir -p "$TARGET_APP/components/ui/components"
mkdir -p "$TARGET_APP/components/ui/utils"

# Copy UI components
cp "$PACKAGES_DIR/ui/src/components/Button.tsx" "$TARGET_APP/components/ui/components/"
cp "$PACKAGES_DIR/ui/src/components/Card.tsx" "$TARGET_APP/components/ui/components/"
cp "$PACKAGES_DIR/ui/src/components/Input.tsx" "$TARGET_APP/components/ui/components/"
cp "$PACKAGES_DIR/ui/src/components/Badge.tsx" "$TARGET_APP/components/ui/components/"
cp "$PACKAGES_DIR/ui/src/components/Skeleton.tsx" "$TARGET_APP/components/ui/components/"

# Copy utils
cp "$PACKAGES_DIR/ui/src/utils/cn.ts" "$TARGET_APP/components/ui/utils/"

# Copy index
cp "$PACKAGES_DIR/ui/src/index.ts" "$TARGET_APP/components/ui/"

log_success "UI components copied"

# =============================================================================
# Step 3: Copy shared feedback components
# =============================================================================

log_info "Copying shared feedback components..."
mkdir -p "$TARGET_APP/components/feedback/components"

# Copy feedback components
cp "$PACKAGES_DIR/feedback/src/components/FeedbackWidget.tsx" "$TARGET_APP/components/feedback/components/"
cp "$PACKAGES_DIR/feedback/src/types.ts" "$TARGET_APP/components/feedback/"
cp "$PACKAGES_DIR/feedback/src/index.ts" "$TARGET_APP/components/feedback/"

log_success "Feedback components copied"

# =============================================================================
# Step 4: Copy database utilities (if app uses @infobank/database)
# =============================================================================

# Check if any file in the app imports @infobank/database
if grep -rq "@infobank/database" "$TARGET_APP" --include="*.ts" --include="*.tsx" 2>/dev/null; then
    log_info "App uses @infobank/database - copying database utilities..."
    mkdir -p "$TARGET_APP/lib/database"

    cp "$PACKAGES_DIR/database/src/client.ts" "$TARGET_APP/lib/database/"
    cp "$PACKAGES_DIR/database/src/server.ts" "$TARGET_APP/lib/database/"
    cp "$PACKAGES_DIR/database/src/types.ts" "$TARGET_APP/lib/database/"

    # Create index.ts for database
    cat > "$TARGET_APP/lib/database/index.ts" << 'EOF'
export { createBrowserClient } from './client';
export { createServerClient } from './server';
export type { Database } from './types';
EOF

    USES_DATABASE=true
    log_success "Database utilities copied to lib/database/"
else
    USES_DATABASE=false
    log_info "App does not use @infobank/database - skipping"
fi

# =============================================================================
# Step 5: Copy AI utilities (if app uses @infobank/ai)
# =============================================================================

# Check if any file in the app imports @infobank/ai
if grep -rq "@infobank/ai" "$TARGET_APP" --include="*.ts" --include="*.tsx" 2>/dev/null; then
    log_info "App uses @infobank/ai - copying AI utilities..."
    mkdir -p "$TARGET_APP/lib/ai"

    cp "$PACKAGES_DIR/ai/src/embeddings.ts" "$TARGET_APP/lib/ai/"
    cp "$PACKAGES_DIR/ai/src/completion.ts" "$TARGET_APP/lib/ai/"

    # Create index.ts for ai
    cat > "$TARGET_APP/lib/ai/index.ts" << 'EOF'
export { generateEmbedding, generateEmbeddings } from './embeddings';
export { generateCompletion, streamCompletion } from './completion';
EOF

    USES_AI=true
    log_success "AI utilities copied to lib/ai/"
else
    USES_AI=false
    log_info "App does not use @infobank/ai - skipping"
fi

# =============================================================================
# Step 6: Update package.json
# =============================================================================

log_info "Updating package.json..."



# Pass environment variables to Node
TARGET_APP="$TARGET_APP" APP_NAME="$APP_NAME" USES_DATABASE="$USES_DATABASE" USES_AI="$USES_AI" node << 'NODEJS_SCRIPT'
const fs = require('fs');
const path = require('path');

const targetApp = process.env.TARGET_APP;
const appName = process.env.APP_NAME;
const usesDatabase = process.env.USES_DATABASE === 'true';
const usesAi = process.env.USES_AI === 'true';
const packageJsonPath = path.join(targetApp, 'package.json');

const pkg = JSON.parse(fs.readFileSync(packageJsonPath, 'utf8'));

// Update name (remove @infobank/ scope)
pkg.name = appName;

// Add required dependencies for UI components
pkg.dependencies = pkg.dependencies || {};
pkg.dependencies['class-variance-authority'] = '^0.7.0';
pkg.dependencies['clsx'] = '^2.1.0';
pkg.dependencies['tailwind-merge'] = '^2.2.0';

// Add database dependencies if needed (replaces @infobank/database)
if (usesDatabase) {
    pkg.dependencies['@supabase/ssr'] = '^0.5.0';
    pkg.dependencies['@supabase/supabase-js'] = '^2.45.0';
}

// Add AI dependencies if needed (replaces @infobank/ai)
if (usesAi) {
    pkg.dependencies['ai'] = '^3.3.0';
    pkg.dependencies['@ai-sdk/openai'] = '^0.0.50';
    pkg.dependencies['openai'] = '^4.55.0';
}

// Remove workspace references
delete pkg.dependencies['@infobank/ui'];
delete pkg.dependencies['@infobank/feedback'];
delete pkg.dependencies['@infobank/database'];
delete pkg.dependencies['@infobank/ai'];
delete pkg.dependencies['@infobank/config'];

// Remove from devDependencies too
if (pkg.devDependencies) {
    delete pkg.devDependencies['@infobank/config'];
    delete pkg.devDependencies['@infobank/ui'];
    delete pkg.devDependencies['@infobank/feedback'];
}

// Update scripts to remove port specifications
if (pkg.scripts) {
    if (pkg.scripts.dev) {
        pkg.scripts.dev = pkg.scripts.dev.replace(/\s*--port\s+\d+/, '');
    }
    if (pkg.scripts.start) {
        pkg.scripts.start = pkg.scripts.start.replace(/\s*--port\s+\d+/, '');
    }
}

// Sort dependencies alphabetically
if (pkg.dependencies) {
    const sorted = {};
    Object.keys(pkg.dependencies).sort().forEach(key => {
        sorted[key] = pkg.dependencies[key];
    });
    pkg.dependencies = sorted;
}

fs.writeFileSync(packageJsonPath, JSON.stringify(pkg, null, 2) + '\n');
NODEJS_SCRIPT

log_success "package.json updated"

# =============================================================================
# Step 7: Update next.config.js/mjs
# =============================================================================

log_info "Updating next.config..."

# Handle both .js and .mjs extensions
NEXT_CONFIG=""
if [ -f "$TARGET_APP/next.config.mjs" ]; then
    NEXT_CONFIG="$TARGET_APP/next.config.mjs"
elif [ -f "$TARGET_APP/next.config.js" ]; then
    NEXT_CONFIG="$TARGET_APP/next.config.js"
fi

if [ -n "$NEXT_CONFIG" ]; then
    # Remove transpilePackages line
    if grep -q "transpilePackages" "$NEXT_CONFIG"; then
        # Use sed to remove the transpilePackages line
        if [[ "$OSTYPE" == "darwin"* ]]; then
            # macOS sed
            sed -i '' "/transpilePackages/d" "$NEXT_CONFIG"
        else
            # Linux sed
            sed -i "/transpilePackages/d" "$NEXT_CONFIG"
        fi
        log_success "Removed transpilePackages from next.config"
    else
        log_info "No transpilePackages found in next.config"
    fi
else
    log_warn "No next.config.js or next.config.mjs found"
fi

# =============================================================================
# Step 8: Update tailwind.config.ts
# =============================================================================

log_info "Updating tailwind.config.ts..."

TAILWIND_CONFIG="$TARGET_APP/tailwind.config.ts"
if [ -f "$TAILWIND_CONFIG" ]; then
    # Remove the packages reference from content array
    if grep -q "packages/ui" "$TAILWIND_CONFIG"; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            # macOS sed - remove line containing packages/ui
            sed -i '' "/packages\/ui/d" "$TAILWIND_CONFIG"
        else
            # Linux sed
            sed -i "/packages\/ui/d" "$TAILWIND_CONFIG"
        fi
        log_success "Removed packages/ui reference from tailwind.config.ts"
    else
        log_info "No packages/ui reference found in tailwind.config.ts"
    fi
else
    log_warn "No tailwind.config.ts found"
fi

# =============================================================================
# Step 9: Update imports in source files
# =============================================================================

log_info "Updating imports in source files..."

# Find all TypeScript/JavaScript files and update imports
find "$TARGET_APP" -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" \) | while read -r file; do
    # Skip node_modules if it exists
    if [[ "$file" == *"node_modules"* ]]; then
        continue
    fi

    # Update @infobank/ui imports to @/components/ui
    if grep -q "@infobank/ui" "$file"; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s|@infobank/ui|@/components/ui|g" "$file"
        else
            sed -i "s|@infobank/ui|@/components/ui|g" "$file"
        fi
        log_info "  Updated imports in $(basename "$file")"
    fi

    # Update @infobank/feedback imports to @/components/feedback
    if grep -q "@infobank/feedback" "$file"; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s|@infobank/feedback|@/components/feedback|g" "$file"
        else
            sed -i "s|@infobank/feedback|@/components/feedback|g" "$file"
        fi
        log_info "  Updated imports in $(basename "$file")"
    fi

    # Update @infobank/database imports to @/lib/database
    if grep -q "@infobank/database" "$file"; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s|@infobank/database|@/lib/database|g" "$file"
        else
            sed -i "s|@infobank/database|@/lib/database|g" "$file"
        fi
        log_info "  Updated database imports in $(basename "$file")"
    fi

    # Update @infobank/ai imports to @/lib/ai
    if grep -q "@infobank/ai" "$file"; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s|@infobank/ai|@/lib/ai|g" "$file"
        else
            sed -i "s|@infobank/ai|@/lib/ai|g" "$file"
        fi
        log_info "  Updated AI imports in $(basename "$file")"
    fi
done

log_success "All imports updated"

# =============================================================================
# Step 10: Create .gitignore if not exists
# =============================================================================

if [ ! -f "$TARGET_APP/.gitignore" ]; then
    log_info "Creating .gitignore..."
    cat > "$TARGET_APP/.gitignore" << 'EOF'
# Dependencies
node_modules/
.pnp
.pnp.js

# Build
.next/
out/
build/
dist/

# Environment
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

# Debug
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# IDE
.idea/
.vscode/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# TypeScript
*.tsbuildinfo
next-env.d.ts

# Vercel
.vercel
EOF
    log_success ".gitignore created"
fi

# =============================================================================
# Summary
# =============================================================================

echo ""
echo "============================================================================="
log_success "Extraction complete!"
echo "============================================================================="
echo ""
echo "Extracted app location: $TARGET_APP"
echo ""
echo "Next steps:"
echo "  1. cd $TARGET_APP"
echo "  2. npm install (or pnpm install)"
echo "  3. npm run dev"
echo ""
echo "Verify the build works:"
echo "  npm run build"
echo ""
echo "If you encounter any issues, check:"
echo "  - All @infobank/* imports have been replaced with @/components/*"
echo "  - package.json has class-variance-authority, clsx, and tailwind-merge"
echo "  - next.config.js doesn't have transpilePackages"
echo ""
