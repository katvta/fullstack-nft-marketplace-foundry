#!/usr/bin/env bash
# Define comportamento estrito para o shell: interrompe a execução se houver erro (e), 
# evita pipes falhando silenciosamente (o pipefail)
set -eo pipefail

# Define o diretório base para configurações do usuário
# Usa XDG_CONFIG_HOME se definido; caso contrário, usa $HOME
BASE_DIR="${XDG_CONFIG_HOME:-$HOME}"

# Diretório principal do rindexer (padrão: ~/.rindexer)
RINDEXER_DIR="${RINDEXER_DIR:-"$BASE_DIR/.rindexer"}"

# Subdiretório onde os binários serão instalados
RINDEXER_BIN_DIR="$RINDEXER_DIR/bin"

# Caminhos para os scripts de atualização e desinstalação
RINDEXERUP_PATH="$RINDEXER_BIN_DIR/rindexerup"
RINDEXERDOWN_PATH="$RINDEXER_BIN_DIR/rindexerdown"

# Detecta o sistema operacional (ex: Linux, Darwin) e arquitetura (ex: x86_64, arm64)
OS_TYPE=$(uname)
ARCH_TYPE=$(uname -m)

# Define variáveis específicas com base no sistema operacional
if [[ "$OS_TYPE" == "Linux" ]]; then
    # Caminho do binário no Linux
    BIN_PATH="$RINDEXER_BIN_DIR/rindexer"
    PLATFORM="linux"
    # Força arquitetura amd64 (x86_64), mesmo que o sistema reporte outra variação
    ARCH_TYPE="amd64"
    EXT="tar.gz"  # Extensão do arquivo baixado

    # Verifica se o comando 'unzip' está disponível; se não, instala via apt
    if ! command -v unzip &> /dev/null; then
        echo "Instalando 'unzip' (necessário para extração de arquivos)..."
        sudo apt-get update && sudo apt-get install -y unzip
    fi

elif [[ "$OS_TYPE" == "Darwin" ]]; then
    # macOS: define caminho do binário, plataforma e extensão
    BIN_PATH="$RINDEXER_BIN_DIR/rindexer"
    PLATFORM="darwin"
    EXT="tar.gz"

    # No macOS, usa arm64 se for Apple Silicon; caso contrário, usa amd64
    if [[ "$ARCH_TYPE" != "arm64" ]]; then
        ARCH_TYPE="amd64"
    fi

elif [[ "$OS_TYPE" == "MINGW"* ]] || [[ "$OS_TYPE" == "MSYS"* ]] || [[ "$OS_TYPE" == "CYGWIN"* ]]; then
    # Ambientes Windows (Git Bash, MSYS2, Cygwin)
    PLATFORM="win32"
    EXT="zip"
    BIN_PATH="$RINDEXER_BIN_DIR/rindexer.exe"  # Binário com extensão .exe

else
    # Sistema não suportado
    echo "Sistema operacional não suportado: $OS_TYPE"
    exit 1
fi

# URLs dos arquivos a serem baixados
# Binário principal do rindexer
BIN_URL="https://rindexer.xyz/releases/${PLATFORM}-${ARCH_TYPE}/rindexer_${PLATFORM}-${ARCH_TYPE}.${EXT}"
# Recursos adicionais (ex: configurações, templates, etc.)
RESOURCES_URL="https://rindexer.xyz/releases/resources.zip"

# Função para exibir mensagens de sucesso (verde)
log() {
   echo -e "\033[1;32m$1\033[0m"
}

# Função para exibir mensagens de erro (vermelho)
error_log() {
    echo -e "\033[1;31m$1\033[0m"
}

# Função de animação de carregamento (spinner)
# Mostra uma rotação simples enquanto comandos demoram
spinner() {
    local text="$1"
    local pid=$!  # PID do último processo em background
    local delay=0.1
    local spinstr='|/-\'
    log "$text"
    while [ "$(ps a | awk '{print $1}' | grep $pid)" ]; do
        local temp=${spinstr#?}
        printf " [%c]  " "$spinstr"
        local spinstr=$temp${spinstr%"$temp"}
        sleep $delay
        printf "\b\b\b\b\b\b"  # Apaga o spinner para atualizar
    done
    echo ""
}

# Trata comandos passados como argumento para o script
case "$1" in
    --local)
        # Instalação usando binário e recursos locais (útil para testes ou CI)
        log "Usando binário local de $LOCAL_BIN_PATH e recursos de $LOCAL_RESOURCES_PATH..."
        cp "$LOCAL_BIN_PATH" "$BIN_PATH"
        unzip -o "$LOCAL_RESOURCES_PATH" -d "$RINDEXER_DIR/resources"
        ;;

    --uninstall)
        # Desinstala completamente o rindexer
        log "Desinstalando rindexer..."
        rm -f "$BIN_PATH" "$RINDEXERUP_PATH"           # Remove binários
        rm -rf "$RINDEXER_DIR/resources"               # Remove recursos
        rmdir "$RINDEXER_BIN_DIR" "$RINDEXER_DIR" 2> /dev/null  # Remove diretórios vazios

        # Remove entradas do rindexer do arquivo de perfil do usuário
        sed -i '' '/rindexerup/d' "$PROFILE"
        sed -i '' '/rindexer/d' "$PROFILE"

        log "Desinstalação concluída! Reinicie o shell ou execute 'source' no seu perfil para finalizar."
        exit 0
        ;;

    *)
        # Comportamento padrão: instalação normal a partir da internet
        log "Preparando a instalação..."

        # Cria o diretório para os binários
        mkdir -p "$RINDEXER_BIN_DIR"

        # Baixa o arquivo do binário
        log "Baixando o pacote do binário de $BIN_URL..."
        curl -sSf -L "$BIN_URL" -o "$RINDEXER_DIR/rindexer.${EXT}"
        log "Pacote do binário baixado para $RINDEXER_DIR/rindexer.${EXT}"

        # Extrai o binário com base na extensão
        log "Extraindo binário..."
        if [[ "$EXT" == "tar.gz" ]]; then
            # Para Linux e macOS: usa tar
            tar -xzvf "$RINDEXER_DIR/rindexer.${EXT}" -C "$RINDEXER_BIN_DIR"
            # Tenta mover o binário esperado; se não existir, usa fallback
            mv "$RINDEXER_BIN_DIR/rindexer_cli" "$BIN_PATH" || mv "$RINDEXER_BIN_DIR/rindexer" "$BIN_PATH"
        else
            # Para Windows (via MSYS/Cygwin): usa unzip
            unzip -o "$RINDEXER_DIR/rindexer.${EXT}" -d "$RINDEXER_BIN_DIR"
            mv "$RINDEXER_BIN_DIR/rindexer_cli.exe" "$BIN_PATH" || mv "$RINDEXER_BIN_DIR/rindexer.exe" "$BIN_PATH"
        fi

        log "Binário extraído para $RINDEXER_BIN_DIR"

        # Cria diretório para recursos
        mkdir -p "$RINDEXER_DIR/resources"

        # Baixa o pacote de recursos
        log "Baixando recursos adicionais de $RESOURCES_URL..."
        curl -sSf -L "$RESOURCES_URL" -o "$RINDEXER_DIR/resources.zip"

        # Extrai os recursos: Linux usa unzip, outros usam tar (assumindo que resources.zip é compatível)
        if [[ "$OS_TYPE" == "Linux" ]]; then
            unzip -o "$RINDEXER_DIR/resources.zip" -d "$RINDEXER_DIR/resources" > /dev/null
        else
            tar -xzf "$RINDEXER_DIR/resources.zip" -C "$RINDEXER_DIR/resources" > /dev/null
        fi

        # Remove o arquivo zip temporário
        rm "$RINDEXER_DIR/resources.zip"
        ;;
esac

# Verifica se o binário foi criado com sucesso antes de prosseguir
if [ -f "$BIN_PATH" ]; then
    chmod +x "$BIN_PATH"  # Torna o binário executável
    log "Binário encontrado e permissões definidas em $BIN_PATH"
else
    error_log "Erro: Binário não encontrado em $BIN_PATH"
    exit 1
fi

# Define qual arquivo de perfil será modificado com base no shell do usuário
PROFILE="${HOME}/.profile"  # Padrão: .profile

case $SHELL in
    */zsh)
        # Zsh: usa .zshenv no diretório ZDOTDIR ou HOME
        PROFILE="${ZDOTDIR:-"$HOME"}/.zshenv"
        ;;
    */bash)
        # Bash: usa .bashrc
        PROFILE="$HOME/.bashrc"
        # Se .bash_profile existir, garante que ele carrega o .bashrc
        if [ -f "$HOME/.bash_profile" ]; then
            grep -q 'source ~/.bashrc' "$HOME/.bash_profile" || { 
                echo -e "# Fonte o .bashrc se existir\nif [ -f ~/.bashrc ]; then\n    source ~/.bashrc\nfi" >> "$HOME/.bash_profile"
                log "Atualizado .bash_profile para carregar o .bashrc"
            }
        fi
        ;;
    */fish)
        # Fish: usa config.fish
        PROFILE="$HOME/.config/fish/config.fish"
        ;;
esac

# Adiciona o diretório do rindexer ao PATH, se ainda não estiver presente
if [[ ":$PATH:" != *":${RINDEXER_BIN_DIR}:"* ]]; then
    echo "export PATH=\"\$PATH:$RINDEXER_BIN_DIR\"" >> "$PROFILE"
    log "PATH atualizado em $PROFILE. Reinicie o terminal ou execute 'source $PROFILE'."
fi

# Adiciona os comandos 'rindexerup' e 'rindexerdown' como aliases no perfil
echo "# Adicionando comandos rindexerup e rindexerdown" >> "$PROFILE"

if [[ "$SHELL" == */fish ]]; then
    # Sintaxe específica do fish
    echo "alias rindexerup 'bash $RINDEXERUP_PATH \$argv'" >> "$PROFILE"
    echo "alias rindexerdown 'bash $RINDEXERDOWN_PATH'" >> "$PROFILE"
else
    # Bash/Zsh: sintaxe com \$@
    echo "alias rindexerup='bash $RINDEXERUP_PATH \$@'" >> "$PROFILE"
    echo "alias rindexerdown='bash $RINDEXERDOWN_PATH'" >> "$PROFILE"
fi

# Cria o script 'rindexerup' (atualiza o rindexer para a versão mais recente)
cat <<EOF > "$RINDEXERUP_PATH"
#!/usr/bin/env bash
set -eo pipefail

echo "Atualizando rindexer..."
if [ "\$1" == "--local" ]; then
    # Atualização usando arquivos locais (para desenvolvimento)
    echo "Usando binário local para atualização..."
    cp "$LOCAL_BIN_PATH" "$BIN_PATH"
    unzip -o "$LOCAL_RESOURCES_PATH" -d "$RINDEXER_DIR/resources" > /dev/null
else
    # Atualização padrão: baixa do servidor
    echo "Baixando a versão mais recente de $BIN_URL..."
    curl -sSf -L "$BIN_URL" -o "$RINDEXER_DIR/rindexer.${EXT}"
    if [[ "$EXT" == "tar.gz" ]]; then
        tar -xzvf "$RINDEXER_DIR/rindexer.${EXT}" -C "$RINDEXER_BIN_DIR"
        mv "$RINDEXER_BIN_DIR/rindexer_cli" "$BIN_PATH" || mv "$RINDEXER_BIN_DIR/rindexer" "$BIN_PATH"
    else
        unzip -o "$RINDEXER_DIR/rindexer.${EXT}" -d "$RINDEXER_BIN_DIR"
        mv "$RINDEXER_BIN_DIR/rindexer_cli.exe" "$BIN_PATH" || mv "$RINDEXER_BIN_DIR/rindexer.exe" "$BIN_PATH"
    fi

    # Atualiza os recursos
    mkdir -p "$RINDEXER_DIR/resources"
    curl -sSf -L "$RESOURCES_URL" -o "$RINDEXER_DIR/resources.zip"
    if [[ "$OS_TYPE" == "Linux" ]]; then
        unzip -o "$RINDEXER_DIR/resources.zip" -d "$RINDEXER_DIR/resources" > /dev/null
    else
        tar -xzf "$RINDEXER_DIR/resources.zip" -C "$RINDEXER_DIR/resources" > /dev/null
    fi
    rm "$RINDEXER_DIR/resources.zip"
fi

# Garante permissões de execução no binário atualizado
chmod +x "$BIN_PATH"
echo "rindexer foi atualizado para a versão mais recente."
EOF

# Torna o script de atualização executável
chmod +x "$RINDEXERUP_PATH"

# Cria o script 'rindexerdown' (desinstala o rindexer)
cat <<EOF > "$RINDEXERDOWN_PATH"
#!/usr/bin/env bash
set -eo pipefail

echo "Desinstalando rindexer..."
rm -f "$BIN_PATH" "$RINDEXERUP_PATH"                    # Remove binários
rm -rf "$RINDEXER_DIR/resources"                       # Remove pasta de recursos
rmdir "$RINDEXER_BIN_DIR" "$RINDEXER_DIR" 2> /dev/null # Remove diretórios (se vazios)

# Remove as entradas do rindexer do arquivo de perfil
sed -i '' '/rindexerup/d' "$PROFILE"
sed -i '' '/rindexer/d' "$PROFILE"

echo "Desinstalação do rindexer concluída!"
EOF

# Torna o script de desinstalação executável
chmod +x "$RINDEXERDOWN_PATH"

# Mensagem final de sucesso
log ""
log "rindexer foi instalado com sucesso!"
log ""
log "Para atualizar o rindexer, execute: 'rindexerup'"
log ""
log "Para desinstalar o rindexer, execute: 'rindexerdown'"
log ""
log "Abra um novo terminal ou execute 'source $PROFILE' e use 'rindexer' para começar."