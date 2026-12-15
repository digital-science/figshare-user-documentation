ARG registry=942286566325.dkr.ecr.eu-west-1.amazonaws.com

# Stage 1: Build the static documentation assets
FROM ${registry}/figshare/ubuntu24.04:3.12 AS build

WORKDIR /app

# The base already has build-essential, make and python3.12-venv.
RUN apt-retry update && apt-retry install --no-install-recommends -y \
    openjdk-21-jre-headless \
    libxml2-dev \
    libxslt1-dev \
    zip \
    && rm -rf /var/lib/apt/lists/*

COPY . .

RUN python3 -m venv /virtualenv
ENV PATH="/virtualenv/bin:$PATH"

ARG ENV_PARAM=development
ARG API_URL=api.figshare.network
ARG API_SCHEME=https

ENV ENV_PARAM=${ENV_PARAM}
ENV API_URL=${API_URL}
ENV API_SCHEME=${API_SCHEME}

RUN pip install --no-cache-dir black
RUN make install ENV=${ENV_PARAM}
RUN make swagger_build API_URL=${API_URL} API_SCHEME=${API_SCHEME}

# Stage 2: Serve the static site using Nginx
FROM ${registry}/figshare/ubuntu24.04:nginx AS deployment
COPY --from=build /app/swagger_documentation /usr/share/nginx/html
EXPOSE 80
