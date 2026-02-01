# Map data processing recipes

# Default octree depth (9 = 512x512x512 for BCF, 8 for CSM)
bcf_depth := "9"
csm_depth := "8"

# Build the mapdata tool
build:
    cargo build --release

# Process source data to all asset formats
assets: build
    @echo "Processing terrain data..."
    ./target/release/mapdata \
        -e assets/source/lidar.laz \
        -c assets/source/ortho.jp2 \
        -r 0.5 \
        -b \
        -o assets/processed/terrain.bin \
        --color-png assets/processed/color.png \
        --height-png assets/processed/height.png
    @echo "Generating grayscale height map..."
    ./target/release/mapdata \
        -e assets/processed/terrain.bin \
        -g \
        -o assets/processed/height_gray.png
    @echo "Assets generated in assets/processed/"

# Generate BCF (Binary Cube Format) from terrain data
bcf: build
    @echo "Generating BCF terrain (depth {{bcf_depth}})..."
    ./target/release/mapdata \
        -e assets/processed/terrain.bin \
        --bcf assets/processed/terrain.bcf \
        --bcf-depth {{bcf_depth}} \
        -g \
        -o /tmp/mapdata_tmp.png
    @rm -f /tmp/mapdata_tmp.png
    @echo "BCF generated: assets/processed/terrain.bcf"

# Generate CSM (CubeScript) from terrain data
csm: build
    @echo "Generating CSM terrain (depth {{csm_depth}})..."
    ./target/release/mapdata \
        -e assets/processed/terrain.bin \
        --csm assets/processed/terrain.csm \
        --bcf-depth {{csm_depth}} \
        -g \
        -o /tmp/mapdata_tmp.png
    @rm -f /tmp/mapdata_tmp.png
    @echo "CSM generated: assets/processed/terrain.csm"

# Generate both BCF and CSM
cube: bcf csm

# Process everything including cube formats
all: assets cube

# Clean processed assets
clean-assets:
    rm -f assets/processed/*.bin assets/processed/*.png assets/processed/*.bcf assets/processed/*.csm
    rm -f output.png

# Show asset info
info:
    @echo "Source files:"
    @ls -lh assets/source/ 2>/dev/null || echo "  (none)"
    @echo ""
    @echo "Processed files:"
    @ls -lh assets/processed/ 2>/dev/null || echo "  (none)"

# Quick test with smaller depth
test-bcf: build
    ./target/release/mapdata \
        -e assets/processed/terrain.bin \
        --bcf assets/processed/terrain_test.bcf \
        --bcf-depth 8 \
        -g \
        -o /tmp/mapdata_tmp.png
    @rm -f /tmp/mapdata_tmp.png
    @ls -lh assets/processed/terrain_test.bcf

# Quick test CSM
test-csm: build
    ./target/release/mapdata \
        -e assets/processed/terrain.bin \
        --csm assets/processed/terrain_test.csm \
        --bcf-depth 6 \
        -g \
        -o /tmp/mapdata_tmp.png
    @rm -f /tmp/mapdata_tmp.png
    @ls -lh assets/processed/terrain_test.csm
    @head -20 assets/processed/terrain_test.csm
