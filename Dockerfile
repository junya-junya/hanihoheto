FROM ruby:3.3.1

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends build-essential libpq-dev postgresql-client git && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY entrypoint.sh /usr/bin/entrypoint
RUN chmod +x /usr/bin/entrypoint

ENV BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_JOBS=4 \
    BUNDLE_RETRY=3

ENTRYPOINT ["entrypoint"]
CMD ["bash"]
