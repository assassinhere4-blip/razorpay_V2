FROM php:8.2-apache

# Install cURL and required extensions
RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev \
    pkg-config \
    ca-certificates \
    curl \
    && docker-php-ext-install curl \
    && rm -rf /var/lib/apt/lists/*

# Install lexiforest/curl-impersonate v2.4.2 (Chrome 136 BoringSSL TLS + HTTP/2 fingerprint).
# Uses curl -fSL so Docker build fails loudly if download fails.
RUN ARCH=$(uname -m) && \
    if [ "$ARCH" = "x86_64" ]; then ARCH_TAG="x86_64"; else ARCH_TAG="aarch64"; fi && \
    curl -fSL "https://github.com/lexiforest/curl-impersonate/releases/download/v2.4.2/curl-impersonate-v2.4.2.${ARCH_TAG}-linux-gnu.tar.gz" \
        -o /tmp/curl-impersonate.tar.gz && \
    mkdir -p /opt/curl-impersonate && \
    tar -xzf /tmp/curl-impersonate.tar.gz -C /opt/curl-impersonate && \
    rm -f /tmp/curl-impersonate.tar.gz && \
    chmod +x /opt/curl-impersonate/curl-impersonate /opt/curl-impersonate/curl_chrome* && \
    /opt/curl-impersonate/curl-impersonate --version

# Enable Apache rewrite module if needed
RUN a2enmod rewrite

# Copy project files to Apache public directory
COPY . /var/www/html/

# Set permissions
RUN chown www-data:www-data /var/www/html -R

# Expose port 80 (Render automatically maps this)
EXPOSE 80
