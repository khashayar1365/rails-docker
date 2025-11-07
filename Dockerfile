FROM ruby:3.3-slim

ARG UID=1000
ARG GID=1000

RUN apt-get update -y && apt-get install -y --no-install-recommends \
    build-essential curl git libpq-dev nodejs ca-certificates pkg-config libyaml-dev \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd -g ${GID} dev && useradd -m -u ${UID} -g ${GID} dev

WORKDIR /workspace
USER dev

ENV BUNDLE_PATH=/workspace/vendor/bundle \
    BUNDLE_USER_HOME=/workspace/.bundle