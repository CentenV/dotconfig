FROM redhat/ubi9:latest

RUN dnf update -y
RUN dnf install git sudo zsh which -y

RUN useradd -m -s $(which zsh) -G wheel containeruser && \
    echo "containeruser ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/containeruser && \
    chmod 0440 /etc/sudoers.d/containeruser

USER containeruser

WORKDIR /home/containeruser

COPY . /home/containeruser/dotconfig

ENTRYPOINT [ "/usr/bin/zsh" ]
