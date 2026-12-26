FROM redhat/ubi9:latest

RUN dnf update -y
RUN dnf install git sudo zsh -y

RUN useradd -m -s $(command -v zsh) -G wheel containeruser && \
    echo "containeruser ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/containeruser && \
    chmod 0440 /etc/sudoers.d/containeruser

USER containeruser

WORKDIR /home/containeruser

COPY --chown=containeruser:containeruser . /home/containeruser/dotconfig

ENTRYPOINT [ "/usr/bin/zsh" ]
