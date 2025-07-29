# Use CUDA 12.1 base image optimized for A100
FROM nvidia/cuda:12.1-devel-ubuntu22.04 as base

# Install Python and essential packages
RUN apt-get update && apt-get install -y \
    python3.10 \
    python3-pip \
    python3-dev \
    git \
    wget \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Install vLLM with CUDA 12.1 support for A100
RUN pip3 install --no-cache-dir \
    vllm[cuda12]==0.6.0 \
    torch==2.4.0+cu121 \
    torchvision==0.19.0+cu121 \
    torchaudio==2.4.0+cu121 \
    --extra-index-url https://download.pytorch.org/whl/cu121

# Install additional A100 optimizations
RUN pip3 install --no-cache-dir \
    flash-attn==2.6.3 \
    xformers==0.0.27.post2 \
    triton==2.3.1

# Copy application code
COPY . /app
WORKDIR /app

# Set A100-optimized environment variables
ENV NVIDIA_VISIBLE_DEVICES=all
ENV NVIDIA_DRIVER_CAPABILITIES=compute,utility
ENV CUDA_DEVICE_ORDER=PCI_BUS_ID
ENV CUDA_VISIBLE_DEVICES=0

# A100-specific optimizations
ENV VLLM_USE_TRITON_FLASH_ATTN=1
ENV VLLM_ATTENTION_BACKEND=FLASHINFER
ENV TORCH_CUDA_ARCH_LIST="8.0"  
ENV NVCC_PREPEND_FLAGS='-ccbin /usr/bin/gcc'

# AMD EPYC CPU optimizations
ENV OMP_NUM_THREADS=12
ENV MKL_NUM_THREADS=12
ENV OPENBLAS_NUM_THREADS=12

# Create non-root user for security
RUN useradd -m -u 1000 vllm-user
RUN chown -R vllm-user:vllm-user /app
USER vllm-user

EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

CMD ["python3", "-m", "vllm.entrypoints.openai.api_server", \
     "--host", "0.0.0.0", \
     "--port", "8000", \
     "--gpu-memory-utilization", "0.95", \
     "--max-model-len", "32768", \
     "--dtype", "bfloat16", \
     "--kv-cache-dtype", "fp8", \
     "--enable-chunked-prefill"]