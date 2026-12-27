FROM redhat/ubi9:latest

RUN dnf update -y
RUN dnf install git sudo zsh -y

# RUN printf '%s\n' \
#         '[charm]' \
#         'name=Charm' \
#         'baseurl=https://repo.charm.sh/yum/' \
#         'enabled=1' \
#         'gpgcheck=1' \
#         'gpgkey=https://repo.charm.sh/yum/gpg.key' \
#         > /etc/yum.repos.d/charm.repo && \
#     rpm --import https://repo.charm.sh/yum/gpg.key && \
#     dnf install gum -y

RUN useradd -m -s $(command -v zsh) -G wheel containeruser && \
    echo "containeruser ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/containeruser && \
    chmod 0440 /etc/sudoers.d/containeruser

USER containeruser

WORKDIR /home/containeruser

COPY --chown=containeruser:containeruser . /home/containeruser/dotconfig

ENTRYPOINT [ "/usr/bin/zsh" ]
