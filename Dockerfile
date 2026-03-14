FROM ubuntu:latest

# Install dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    libpam0g-dev \
    pamtester \
    pkg-config \
    libssl-dev

# Install Rust
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
ENV PATH="/root/.cargo/bin:${PATH}"

WORKDIR /app
COPY . .

# Build the project
RUN cargo build

# Install BRID
# Cargo builds cdylib with 'lib' prefix by default unless crate-type is specified or lib.name is set
RUN cp target/debug/liblibpam_brid.so /lib/x86_64-linux-gnu/security/pam_brid.so && \
    cp target/debug/brid-helper /usr/local/bin/brid-helper

# Setup a test user
RUN useradd -m testuser && \
    echo "testuser:password" | chpasswd

# Configure a test PAM service
RUN echo "auth required pam_brid.so" > /etc/pam.d/brid-test

# Add tests
RUN chmod +x run-tests.sh

CMD ["/bin/bash", "./run-tests.sh"]
