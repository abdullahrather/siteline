# Dictation

A worker says what they did, and the app turns it into notes and materials. Dictation needs two local servers. Without them the app doesn't offer it.

1. **Whisper**, for the words: [speaches](https://speaches.ai), an OpenAI-compatible speech server.

   ```bash
   docker run -d --name speaches -p 8001:8000 ghcr.io/speaches-ai/speaches:latest-cpu
   curl -X POST http://localhost:8001/v1/models/Systran/faster-whisper-small
   ```

   With an NVIDIA GPU, use the `latest-cuda` image with `--gpus all`.
2. **Ollama**, to sort the words into notes and materials: install it from [ollama.com](https://ollama.com), then `ollama pull qwen3.5:9b`.
3. In `server/.env`, point the server at both. From the server container, the host is `host.docker.internal`:

   ```
   DICTATION_WHISPER_URL=http://host.docker.internal:8001
   DICTATION_OLLAMA_URL=http://host.docker.internal:11434
   ```

   `DICTATION_WHISPER_MODEL` and `DICTATION_OLLAMA_MODEL` choose other models.

Then restart the server. Workers get a **Dictate** button under **Work done**. The app records 16 kHz mono and sends it with the app's language (English or German); nothing is saved until the worker adds it to the job. On a laptop with speaches on the CPU and Ollama on the GPU, a 15-second recording took about 8 seconds once the model was loaded, and about 20 the first time. Browsers allow the microphone only over HTTPS or from `localhost`.
