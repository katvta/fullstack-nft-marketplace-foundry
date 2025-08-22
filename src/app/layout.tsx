// app/layout.tsx
import type { Metadata } from "next"
import "./globals.css"
import Header from "@/components/Header"
import { type ReactNode } from "react"
import { Providers } from "./providers"

/**

@metadata Metadados da Aplicação
@description Define informações básicas sobre o marketplace de NFTs
@security NOTA: Metadados claros ajudam a prevenir phishing ao identificar
claramente a aplicação legítima para os usuários
*/
export const metadata: Metadata = {
title: "Marketplace de NFTs",
description: "Um marketplace não custodial para NFTs",
}

/**

@layout Layout Raiz da Aplicação
@description Estrutura principal que envolve todas as páginas da aplicação
@security NOTA: Implementa uma arquitetura de provedores bem estruturada
para gerenciamento seguro de estado da blockchain
/
export default function RootLayout(props: { children: ReactNode }) {
return (
<html lang="en">
<head>
<link rel="icon" href="/nft-marketplace.png" sizes="any" />
</head>
<body className="bg-zinc-50">
{/
* @security ARQUITETURA DE PROVEDORES
* A ordem dos providers é crítica para o funcionamento correto:
* 1. WagmiProvider - Gerencia conexão com a blockchain
* 2. QueryClientProvider - Gerencia estado de dados off-chain
* 3. RainbowKitProvider - Gerencia interface de carteira
*
* @critical IMPORTANTE: Esta ordem garante que os hooks de blockchain
* estejam disponíveis em todos os componentes filhos
*/}
<Providers>
<Header />
{props.children}
</Providers>
</body>
</html>
)
}