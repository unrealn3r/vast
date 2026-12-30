#!/bin/bash
# Vast.ai provisioning script for Qwen Image 2.1 dataset generator
echo "=== Starting provisioning ==="

echo "=== Installing custom nodes ==="
cd /workspace/ComfyUI/custom_nodes || exit 1

# ComfyUI Manager
if [ ! -d "ComfyUI-Manager" ]; then
  git clone --depth 1 https://github.com/Comfy-Org/ComfyUI-Manager
fi
pip install -q -r ComfyUI-Manager/requirements.txt || true

# rgthree-comfy (Power Lora Loader used in Sampling Units)
if [ ! -d "rgthree-comfy" ]; then
  git clone --depth 1 https://github.com/rgthree/rgthree-comfy
fi

# KJNodes (SetNode / GetNode heavily used in the workflow)
if [ ! -d "ComfyUI-KJNodes" ]; then
  git clone --depth 1 https://github.com/kijai/ComfyUI-KJNodes
fi
pip install -q -r ComfyUI-KJNodes/requirements.txt || true

# Fill-Nodes (kept from your old script)
if [ ! -d "ComfyUI_Fill-Nodes" ]; then
  git clone --depth 1 https://github.com/filliptm/ComfyUI_Fill-Nodes
fi
pip install -q -r ComfyUI_Fill-Nodes/requirements.txt || true

# ComfyUI-GGUF (optional, kept)
if [ ! -d "ComfyUI-GGUF" ]; then
  git clone --depth 1 https://github.com/city96/ComfyUI-GGUF
fi
pip install -q -r ComfyUI-GGUF/requirements.txt || true

# Mobile Frontend (kept)
if [ ! -d "comfyui-mobile-frontend" ]; then
  git clone --depth 1 https://github.com/cosmicbuffalo/comfyui-mobile-frontend
fi

# 10SOR Regeneration Gate
if [ ! -d "ComfyUI-10SOR-Regeneration-Gate" ]; then
  git clone --depth 1 https://github.com/10sorlabs/ComfyUI-10SOR-Regeneration-Gate.git
fi
# Install requirements if present
if [ -f "ComfyUI-10SOR-Regeneration-Gate/requirements.txt" ]; then
  pip install -q -r ComfyUI-10SOR-Regeneration-Gate/requirements.txt || true
fi

echo "=== Downloading models ==="
BASE="/workspace/ComfyUI/models"
mkdir -p "$BASE/diffusion_models" "$BASE/text_encoders" "$BASE/vae" "$BASE/loras"

# ---------- Official Qwen Image 2.1 models ----------
echo "--- Official Qwen-Image 2.1 ---"
wget -c -O "$BASE/vae/qwen_image_2.1_vae_bf16.safetensors" \
  "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/vae/qwen_image_2.1_vae_bf16.safetensors" || true

wget -c -O "$BASE/text_encoders/qwen3vl_8b_bf16.safetensors" \
  "https://huggingface.co/Comfy-Org/Qwen3-VL/resolve/main/text_encoders/qwen3vl_8b_bf16.safetensors" || true

wget -c -O "$BASE/loras/qwen_image_2.1_turbo_lora_avg_rank_178_bf16.safetensors" \
  "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/main/loras/qwen_image_2.1_turbo_lora_avg_rank_178_bf16.safetensors" || true

# Optional smaller text encoder / Krea models
wget -c -O "$BASE/text_encoders/qwen3vl_4b_fp8_scaled.safetensors" \
  "https://huggingface.co/Comfy-Org/Krea-2/resolve/main/text_encoders/qwen3vl_4b_fp8_scaled.safetensors" || true

wget -c -O "$BASE/diffusion_models/krea2_turbo_fp8_scaled.safetensors" \
  "https://huggingface.co/Comfy-Org/Krea-2/resolve/main/diffusion_models/krea2_turbo_fp8_scaled.safetensors" || true

wget -c -O "$BASE/diffusion_models/REDQW21-UNLOCKED-v2-FP8-ComfyMCP-builtwithqwen.safetensors" \
  "https://huggingface.co/Comfy-Org/Krea-2/resolve/main/diffusion_models/krea2_turbo_fp8_scaled.safetensors" || true

# ---------- Custom models from your public HF repo (unrealn3r/10sora) ----------
echo "--- Custom models from unrealn3r/10sora ---"
HF_REPO="unrealn3r/10sora"

wget -c -O "$BASE/diffusion_models/REDQW21-UNLOCKED-v2-FP8-ComfyMCP-builtwithqwen.safetensors" \
  "https://huggingface.co/${HF_REPO}/resolve/main/REDQW21-UNLOCKED-v2-FP8-ComfyMCP-builtwithqwen.safetensors" || true

wget -c -O "$BASE/loras/bfs_head_v1.1_qwen_2.1.safetensors" \
  "https://huggingface.co/${HF_REPO}/resolve/main/bfs_head_v1.1_qwen_2.1.safetensors" || true

wget -c -O "$BASE/loras/lenovo_qwen21.safetensors" \
  "https://huggingface.co/${HF_REPO}/resolve/main/lenovo_qwen21.safetensors" || true

wget -c -O "$BASE/loras/NSFW Qwen by TheseAlpacas V2.safetensors" \
  "https://huggingface.co/${HF_REPO}/resolve/main/NSFW%20Qwen%20by%20TheseAlpacas%20V2.safetensors" || true

wget -c -O "$BASE/loras/Qwen21 - Cameltoe.safetensors" \
  "https://huggingface.co/${HF_REPO}/resolve/main/Qwen21%20-%20Cameltoe.safetensors" || true

wget -c -O "$BASE/loras/krea2_film_texture_qwen21_r64_000002500.safetensors" \
  "https://huggingface.co/${HF_REPO}/resolve/main/krea2_film_texture_qwen21_r64_000002500.safetensors" || true

# Extra VAE (optional)
wget -c -O "$BASE/vae/krea2RealVae_v10.safetensors" \
  "https://huggingface.co/LS110824/vae/resolve/main/krea2RealVae_v10.safetensors" || true

# ---------- Wan 2.2 (kept from your old script, still optional) ----------
echo "--- Wan 2.2 (optional) ---"
wget -c -O "$BASE/diffusion_models/wan2.2_i2v_high_noise_14B_fp8_scaled.safetensors" \
  "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_i2v_high_noise_14B_fp8_scaled.safetensors" || true
wget -c -O "$BASE/diffusion_models/wan2.2_i2v_low_noise_14B_fp8_scaled.safetensors" \
  "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_i2v_low_noise_14B_fp8_scaled.safetensors" || true
wget -c -O "$BASE/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" \
  "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" || true
wget -c -O "$BASE/vae/wan_2.1_vae.safetensors" \
  "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" || true

echo "=== Downloading ship2hf.sh ==="
wget -c -O /workspace/ship2hf.sh \
  "https://raw.githubusercontent.com/unrealn3r/vast/refs/heads/main/ship2hf.sh" || true
chmod +x /workspace/ship2hf.sh

echo "=== Downloading workflows from private Hugging Face bucket ==="
WORKFLOW_DIR="/workspace/ComfyUI/user/default/workflows"
mkdir -p "$WORKFLOW_DIR"
if [ -n "$HF_TOKEN" ]; then
  hf buckets sync hf://buckets/unrealn3r/workflows "$WORKFLOW_DIR" || true
  echo "Workflows synced to $WORKFLOW_DIR"
  ls -la "$WORKFLOW_DIR"
else
  echo "Warning: HF_TOKEN not set, skipping private workflow download"
fi

echo "=== Downloading extra LoRAs from private Hugging Face bucket ==="
LORA_DIR="/workspace/ComfyUI/models/loras"
mkdir -p "$LORA_DIR"
if [ -n "$HF_TOKEN" ]; then
  hf buckets sync hf://buckets/unrealn3r/vast_loras "$LORA_DIR" || true
  echo "Extra LoRAs synced to $LORA_DIR"
  ls -la "$LORA_DIR"
else
  echo "Warning: HF_TOKEN not set, skipping private LoRA download"
fi

echo "=== Provisioning complete ==="
echo "Restart ComfyUI if it is already running."
