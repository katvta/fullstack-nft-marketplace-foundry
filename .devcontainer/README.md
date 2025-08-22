## Marketplace de NFTs – Container de Desenvolvimento

Este container de desenvolvimento fornece um ambiente consistente e pré-configurado para construir, executar e testar o projeto Marketplace de NFTs. Ele inclui todas as ferramentas e dependências necessárias para um fluxo de trabalho completo de desenvolvimento Web3 full-stack.

## Pré-requisitos

Certifique-se de que as seguintes ferramentas estejam instaladas em sua máquina host antes de usar o container de desenvolvimento:

- [Docker](https://www.docker.com/get-started/)  
  *Comentário técnico: Docker é essencial para containers de desenvolvimento, pois permite criar ambientes isolados com todas as dependências necessárias. A versão recomendada é a mais recente estável para evitar problemas de compatibilidade.*

- [Git](https://git-scm.com/downloads)  
  *Comentário técnico: Git é necessário para clonar o repositório e gerenciar o controle de versão. Certifique-se de configurar suas credenciais antes de começar.*

- [Visual Studio Code](https://code.visualstudio.com/) com a [extensão Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)  
  *Comentário técnico: A extensão Dev Containers do VS Code facilita a criação, gerenciamento e trabalho dentro de containers de desenvolvimento sem necessidade de configuração manual complexa.*

> 💡 Você também pode usar outro IDE que suporte containers de desenvolvimento se preferir.

## Primeiros Passos

1. **Clone o Repositório**
    ```bash
    git clone https://github.com/cyfrin/ts-nft-marketplace-cu
    ```
    *Comentário técnico: Este comando cria uma cópia local do repositório no seu sistema. Certifique-se de ter acesso de leitura ao repositório.*

2. **Abra no VS Code**
    - Inicie o VS Code.
    - Abra a pasta do projeto clonado.

3. **Abra no Container de Desenvolvimento**
    - Pressione `F1` (ou `Cmd + Shift + P` no macOS).
    - Selecione `Dev Containers: Reopen in Container`.
    - O VS Code irá construir o container e abrir o workspace dentro dele.
    *Comentário técnico: Este processo pode levar alguns minutos na primeira execução, pois o Docker precisa baixar as imagens necessárias e configurar o ambiente. Após a primeira inicialização, os containers subsequentes serão iniciados mais rapidamente.*

## Observações Importantes

- Ao executar a blockchain local Anvil, **você deve torná-la acessível à máquina host**.
  
  Use o seguinte comando em vez do padrão:
  ```bash
  pnpm anvil --host 0.0.0.0
  ```

  Isso garante que o Metamask (ou qualquer cliente fora do container) possa se conectar à instância do Anvil.
  *Comentário técnico: Por padrão, o Anvil escuta apenas no localhost do container. Ao especificar --host 0.0.0.0, você permite conexões de qualquer endereço IP, tornando-o acessível para aplicativos na sua máquina host, como o Metamask. Isso é crucial para testes reais de integração com carteiras Web3.*

*Comentário adicional: Este container de desenvolvimento é especialmente útil para projetos Web3, pois garante que todos os membros da equipe tenham exatamente o mesmo ambiente, eliminando problemas do tipo "funciona na minha máquina". Ele inclui pré-configurações para ferramentas comuns de desenvolvimento Ethereum como Hardhat, Ethers.js, e outras bibliotecas necessárias para interagir com contratos inteligentes e redes blockchain.*