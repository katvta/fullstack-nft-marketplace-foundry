// app/page.tsx
"use client"

import { useAccount } from "wagmi"
import RecentlyListedNFTs from "@/components/RecentlyListed"

/**

@page Página Inicial do Marketplace
@description Exibe os NFTs recentemente listados para venda
@security NOTA: Implementa verificação básica de conexão de carteira
*/
export default function Home() {
const { isConnected } = useAccount()
return (
<main>
{/*
* @security CHECK DE CONEXÃO DE CARTEIRA
* Verifica se o usuário está conectado antes de exibir conteúdo sensível
*
* @critical IMPORTANTE: Esta verificação é essencial para prevenir
* que usuários não autenticados acessem funcionalidades de
* marketplace que exigem interação com a blockchain
*/}
{!isConnected ? (
<div className="flex items-center justify-center p-4 md:p-6 xl:p-8">
Por favor, conecte uma carteira
</div>
) : (
<div className="flex items-center justify-center p-4 md:p-6 xl:p-8">
<RecentlyListedNFTs />
</div>
)}
</main>
)
}