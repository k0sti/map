# Map data processing recipes

# Default BCF depth (9 = 512x512x512, good balance of quality and size)
bcf_depth := "9"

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

# Process everything including BCF
all: assets bcf

# Clean processed assets
clean-assets:
    rm -f assets/processed/*.bin assets/processed/*.png assets/processed/*.bcf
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
