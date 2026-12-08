---
name: hf-video-generation
description: Generate short AI video clips with Hugging Face Inference Providers (Wan, HunyuanVideo, LongCat). Use when the user asks for text-to-video or image-to-video with their Hugging Face token.
---

# Hugging Face video generation

OpenCode cannot call video models itself; its Hugging Face provider only lists chat/coding models. Generate clips with a small script instead.

## Prerequisites

- `HF_TOKEN` is exported from `~/.env.private`. Check with `echo ${HF_TOKEN:+set}` and never print the token.
- Video is billed per request through Hugging Face Inference Providers. Confirm before a batch; free credits are small.
- If the token is missing from the shell, restart OpenCode from a terminal that loads `~/.env.private`.

## Text to video

```python
# gen.py
from huggingface_hub import InferenceClient

client = InferenceClient(provider="fal-ai")  # reads HF_TOKEN
video = client.text_to_video(
    "A cat surfing at sunset, cinematic",
    model="Wan-AI/Wan2.2-T2V-A14B",
)
open("out.mp4", "wb").write(video)
```

Run: `uv run --with huggingface_hub python gen.py`. Generation can take minutes.

Models seen on Hugging Face providers (availability changes; check the model page):

| Model | Use |
|---|---|
| `Wan-AI/Wan2.2-T2V-A14B` | Best-quality Wan text-to-video |
| `Wan-AI/Wan2.2-TI2V-5B` | Faster/cheaper; text or image input |
| `tencent/HunyuanVideo-1.5` | Strong alternative |
| `meituan-longcat/LongCat-Video` | Longer clips |

For image-to-video, use `InferenceClient.image_to_video` with an image-capable model such as `Wan-AI/Wan2.2-TI2V-5B`. Providers include `fal-ai` and `wavespeed`.

## Limits

- Clips are short (roughly 5 seconds, up to 720p), then edited into the final video.
- Generated footage has fake UI and garbled text. Do not use it for product promos that must show the real app; use real captures or drawn UI instead. Good uses: mood shots, backgrounds, textures, light animation of a poster.
- For "code-to-video", have a coding model write Manim or Remotion code and render that; no model turns code directly into video.
