# NFT Marketplace – Plataforma Full-Stack para Listagem e Compra de NFTs

## Visão Geral do Projeto

Este projeto implementa um marketplace de NFTs completo, com suporte a listagem, compra, verificação de compliance e pagamentos em USDC. Diferente de marketplaces tradicionais, este projeto integra:

- **Indexação em Tempo Real**: Utiliza rindexer para manter dados atualizados
- **Verificação de Compliance**: Integração com Circle API para verificação de endereços
- **Pagamentos em USDC**: Suporte a transações estáveis com moeda fiduciária digital
- **Arquitetura Full-Stack**: Frontend moderno com Next.js 13 e TypeScript

O marketplace é composto por três componentes principais:

1. **Camada de Contratos Inteligentes**:
   - Contrato de NFTs personalizados (CakeNFT, MoodNFT)
   - Contrato de marketplace com funcionalidades de listagem e compra
   - Mocks de USDC para testes

2. **Sistema de Indexação**:
   - rindexer para processamento de eventos
   - GraphQL API para consulta de dados
   - Banco de dados PostgreSQL para armazenamento

3. **Interface de Usuário**:
   - Next.js 13 com App Router
   - Integração com RainbowKit e WalletConnect
   - Componentes reutilizáveis para listagem e compra

---

## Fluxo Operacional Detalhado

### Listagem de NFT
1. O usuário conecta sua carteira (MetaMask, Rainbow, etc.)
2. Seleciona um NFT para listar
3. Define o preço em USDC
4. O contrato `NftMarketplace` registra a listagem
5. O rindexer detecta o evento e atualiza o banco de dados
6. O NFT aparece na seção "Recentemente Listados" do frontend

### Compra de NFT
1. O comprador seleciona um NFT listado
2. Aprovada a transferência de USDC para o marketplace
3. O contrato verifica o compliance do endereço
4. Se aprovado, o NFT é transferido para o comprador
5. O pagamento é distribuído para o vendedor
6. O rindexer atualiza o estado do NFT

### Verificação de Compliance
1. Antes da transação, o endereço do comprador é verificado
2. A API do Circle é consultada para validar o endereço
3. Se a verificação falhar, a transação é bloqueada
4. O resultado é armazenado para auditoria futura

---

## Mecanismos de Segurança Implementados

### Verificação de Compliance
- Integração com Circle API para verificação de endereços
- Bloqueio automático de transações com endereços não verificados
- Logs detalhados para auditoria de conformidade
- Configuração flexível para habilitar/desabilitar verificação

### Pagamento Seguro em USDC
- Uso de USDC como moeda estável para evitar volatilidade
- Aprovação explícita de gastar USDC antes da transação
- Verificação de saldo suficiente antes da compra
- Proteção contra reentrância em todas as funções críticas

### Indexação Segura
- Processamento isolado de eventos via rindexer
- Validação rigorosa de dados antes do armazenamento
- Proteção contra injeção de dados maliciosos
- Monitoramento de integridade dos dados

### Proteção contra Reentrância
- Uso de `ReentrancyGuard` do OpenZeppelin
- Padrão Checks-Effects-Interactions em todas as transações
- Validações de estado antes de transferências
- Limites de gas configuráveis para evitar ataques

---

## Detalhes Técnicos da Implementação

### Contratos Inteligentes
- **CakeNft.sol**: NFTs temáticos com metadados personalizados
- **MoodNft.sol**: NFTs baseados em emoções com SVG dinâmico
- **NftMarketplace.sol**: Contrato central do marketplace
  - Listagem de NFTs com preço em USDC
  - Compra com verificação de compliance
  - Cancelamento de listagens
  - Distribuição de pagamentos

### Arquitetura Frontend
- **App Router**: Estrutura baseada em diretórios do Next.js 13
- **RainbowKit**: UI simplificada para conexão de carteiras
- **Wagmi**: Camada de interação com blockchain
- **GraphQL**: Consulta de dados indexados via rindexer
- **Componentes Reutilizáveis**:
  - `NFTBox`: Exibição de NFTs listados
  - `ListNftForm`: Formulário de listagem
  - `RecentlyListed`: Componente para NFTs recentes

### Sistema de Indexação
- **rindexer**: Processamento de eventos de blockchain
- **PostgreSQL**: Armazenamento estruturado de dados
- **GraphQL API**: Consulta eficiente de dados
- **Docker**: Isolamento e portabilidade do ambiente

---

# Configuração do Ambiente

## 1. Git

Necessário para clonar o repositório e gerenciar submódulos.

**Instalação (Linux - Debian/Ubuntu):**
```bash
sudo apt update && sudo apt install git -y
```

**Verificação:**
```bash
git --version
# Deve retornar algo como: git version 2.34.1
```

## 2. Node.js e pnpm

Usado para o frontend e scripts de desenvolvimento.

**Instalação (Linux - Debian/Ubuntu):**
```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
source ~/.bashrc
nvm install 18
npm install -g pnpm
```

**Verificação:**
```bash
node --version
# Deve retornar algo como: v18.18.2
pnpm --version
# Deve retornar algo como: 8.15.6
```

## 3. Foundry (Forge, Anvil, Cast)

Kit de desenvolvimento profissional para Solidity.

**Instalação:**
```bash
curl -L https://foundry.paradigm.xyz | bash
source ~/.bashrc
foundryup
```

**Verificação:**
```bash
forge --version
# Deve retornar algo como: forge 0.10.0 (a12bc3d 2023-09-15T12:30:45.123456Z)
anvil --version
# Deve retornar algo como: anvil 0.10.0 (a12bc3d 2023-09-15T12:30:45.123456Z)
```

## 4. Docker

Necessário para o sistema de indexação com rindexer.

**Instalação (Linux - Debian/Ubuntu):**
```bash
sudo apt install docker.io docker-compose -y
sudo systemctl enable docker
sudo systemctl start docker
sudo usermod -aG docker $USER
```

**Verificação:**
```bash
docker --version
# Deve retornar algo como: Docker version 27.4.0, build bde2b89
docker-compose --version
# Deve retornar algo como: docker-compose version 2.24.7
```

## 5. rindexer

Sistema de indexação para dados de blockchain.

**Instalação:**
```bash
pnpm add -g rindexer
```

**Verificação:**
```bash
rindexer --version
# Deve retornar algo como: rindexer 0.15.2
```

---

# Inicialização do Projeto

```bash
git clone https://github.com/cyfrin/ts-nft-marketplace-cu
cd nft-marketplace
make
```

O comando `make` executa sequencialmente:
1. Remoção segura de submódulos existentes
2. Instalação de dependências (forge-std, OpenZeppelin)
3. Compilação dos contratos
4. Execução de testes unitários
5. Inicialização do ambiente de desenvolvimento
6. Configuração do indexer
7. Inicialização do frontend

Este é o fluxo padrão recomendado para configuração completa do projeto após o clone.

---

# Comandos Principais

## Iniciar Ambiente de Desenvolvimento
```bash
make dev
```

Este comando inicia três processos em paralelo:
- Nó local Anvil
- Sistema de indexação rindexer
- Frontend Next.js

## Testes Unitários
```bash
make test
```

Para testes específicos:
```bash
make test ARGS="--match-test testListNft"
```

## Cobertura de código
```bash
forge coverage
forge coverage --report debug
```

## Formatação de código
```bash
make format
```

## Estrutura do projeto
```bash
make scope
```

Exporta a estrutura para um arquivo:
```bash
make scopefile
```

## Análise de Segurança
```bash
make slither
make aderyn
```

---

# Fluxo de Desenvolvimento Recomendado

Para desenvolvimento eficiente, siga esta sequência:

1. **Configurar ambiente**
   ```bash
   make
   ```

2. **Iniciar ambiente de desenvolvimento**
   ```bash
   make dev
   ```

3. **Conectar Metamask**
   - Adicione a rede Anvil (Chain ID: 31337)
   - Importe as chaves privadas 0 e 9
   - Conecte a conta 0 ao frontend

4. **Listar um NFT**
   - Acesse a página `/list-nft`
   - Selecione um NFT e defina o preço
   - Confirme a transação

5. **Testar compra**
   - Mude para a conta 9 no Metamask
   - Acesse a página do NFT listado
   - Compre o NFT e confirme a transação

---

# Arquitetura Detalhada

## Contratos (`./foundry/src/`)

### NFTs
- `CakeNft.sol`: NFTs temáticos com metadados personalizados
  - Geração de SVG dinâmico
  - Metadados armazenados on-chain
- `MoodNft.sol`: NFTs baseados em emoções
  - SVGs diferentes para estados emocionais
  - Metadados simples e eficientes

### Marketplace
- `NftMarketplace.sol`: Contrato central do marketplace
  - Listagem de NFTs com preço em USDC
  - Compra com verificação de compliance
  - Cancelamento de listagens
  - Distribuição de pagamentos
- `MockUSDC.sol`: Implementação de teste para USDC
  - Minting ilimitado para testes
  - Compatibilidade com ERC20 padrão

**Versão do Solidity:** 0.8.20  
**Modo de Otimização:** Ativado (200 rodadas)

## Frontend (`./src/`)

### Páginas
- `app/page.tsx`: Página inicial com NFTs recentes
- `app/list-nft/page.tsx`: Formulário de listagem
- `app/buy-nft/[contractAddress]/[tokenId]/page.tsx`: Página de compra

### Componentes
- `components/NFTBox.tsx`: Exibição de NFTs listados
- `components/RecentlyListed.tsx`: Componente para NFTs recentes
- `components/ListNftForm.tsx`: Formulário de listagem
- `components/Header.tsx`: Cabeçalho com conexão de carteira

### Utilitários
- `utils/formatPrice.ts`: Formatação de preços em USDC
- `constants.ts`: Endereços de contratos e configurações
- `rainbowKitConfig.tsx`: Configuração do RainbowKit

---

# Atores e Permissões

| Atores | Permissões | Responsabilidades |
|--------|------------|-------------------|
| **NFT Owner** | - Listar NFTs<br>- Cancelar listagens | - Definir preço de venda<br>- Receber pagamento após venda |
| **Comprador** | - Comprar NFTs listados | - Aprovar gasto de USDC<br>- Pagar preço listado |
| **Marketplace** | - Processar listagens<br>- Processar compras | - Verificar compliance<br>- Distribuir pagamentos |
| **Desenvolvedor** | - Deploy de contratos<br>- Configurar indexer | - Manter frontend atualizado<br>- Monitorar integridade |

---

# Limitações Técnicas Conhecidas

### Verificação de Compliance
- Requer configuração de API Key da Circle
- Pode adicionar latência às transações
- **Mitigação**: Implementar cache para endereços verificados

### Indexação em Tempo Real
- Pode haver pequeno atraso na atualização da UI
- Requer configuração adequada do rindexer
- **Mitigação**: Configurar polling mais frequente

### Dependência de USDC
- Apenas suporta USDC como moeda de pagamento
- Requer aprovação explícita de gastar USDC
- **Mitigação**: Adicionar suporte a múltiplas moedas

### Ambiente Local
- Configuração mais complexa que projetos frontend simples
- Requer múltiplos processos em execução
- **Mitigação**: Documentar claramente os requisitos

---

# Escopo Completo da Auditoria

| Categoria | Detalhes |
|-----------|----------|
| **Contratos em Escopo** | <pre>foundry/src/<br>  ├── CakeNft.sol<br>  ├── MockUSDC.sol<br>  ├── MoodNft.sol<br>  └── NftMarketplace.sol</pre> |
| **Versão do Solidity** | 0.8.20 |
| **Modo de Otimização** | Ativado (200 rodadas) |
| **Testes Incluídos** | <pre>foundry/test/<br>  ├── CakeNftTest.t.sol<br>  ├── mocks/<br>  │   └── Mocks.sol<br>  └── NftMarketplaceTest.t.sol</pre> |
| **Frontend em Escopo** | <pre>src/<br>  ├── app/<br>  ├── components/<br>  ├── constants.ts<br>  ├── rainbowKitConfig.tsx<br>  └── utils/</pre> |
| **Sistema de Indexação** | rindexer com PostgreSQL |
| **Ferramentas de Verificação** | Slither, Aderyn, testes de integração |

---

# Fluxo de Auditoria Recomendado

Para uma auditoria completa, siga esta sequência:

1. **Análise Estática Inicial**
   ```bash
   make slither
   make aderyn
   ```

2. **Testes Unitários**
   ```bash
   make test
   ```

3. **Testes de Integração**
   ```bash
   make dev
   # Testar fluxos completos de listagem e compra
   ```

4. **Análise de Cobertura**
   ```bash
   forge coverage --report debug
   ```

5. **Verificação Manual de Casos Críticos**
   - Testar listagem com preços extremos
   - Testar compra com saldo insuficiente
   - Testar verificação de compliance falha
   - Testar cancelamento de listagem após compra

---

# Considerações para Auditores

### Pontos Críticos para Verificação
1. **Verificação de Compliance**: Confirme que transações são bloqueadas com endereços não verificados.
2. **Pagamento em USDC**: Valide que os fluxos de aprovação e transferência são seguros.
3. **Reentrância**: Verifique que todas as funções críticas estão protegidas.
4. **Indexação**: Confirme que os dados do indexer correspondem ao estado da blockchain.

### Testes Específicos Recomendados
- Testar compra com endereço bloqueado pela Circle API
- Testar listagem com preço zero
- Testar cancelamento de listagem enquanto está sendo comprada
- Testar múltiplas listagens do mesmo NFT
- Testar integração completa com o frontend

### Relatório de Encontrados
Qualquer vulnerabilidade crítica deve ser documentada com:
1. Descrição clara do problema
2. Caminho de execução que leva à vulnerabilidade
3. Impacto potencial
4. Sugestão de correção
5. Código de teste que reproduz o problema