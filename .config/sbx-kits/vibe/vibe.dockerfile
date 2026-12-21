FROM docker/sandbox-templates:shell

USER agent
ENV PATH=/home/agent/.local/bin:$PATH \
    IS_SANDBOX=1

# uv (if the template lacks it) + mistral-vibe as a uv tool; uv fetches a
# matching Python itself.
RUN command -v uv >/dev/null 2>&1 || curl -LsSf https://astral.sh/uv/install.sh | sh
RUN uv tool install mistral-vibe

COPY --chown=agent:agent files/config.toml /home/agent/.vibe/config.toml
COPY --chown=agent:agent files/AGENTS.md /home/agent/.vibe/AGENTS.md

# --trust: the sandbox is the trust boundary, skip vibe's per-folder prompt.
ENTRYPOINT ["vibe", "--trust"]
CMD []
