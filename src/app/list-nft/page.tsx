// app/list-nft/page.tsx
"use client"

import { useAccount, useChainId } from "wagmi"
import { ConnectButton } from "@rainbow-me/rainbowkit"
import { chainsToContracts } from "@/constants"
import ListNftForm from "@/components/ListNftForm"

/**

@page Página de Listagem de NFT
@description Permite ao usuário listar seu NFT para venda no marketplace
@security NOTA: Implementa verificações essenciais antes de acessar o formulário de listagem
*/
export default function ListNftPage() {
const account = useAccount()
const chainId = useChainId()
/**
@security VALIDAÇÃO DE REDE PARA MARKETPLACE
Verifica se a rede atual possui um endereço de marketplace configurado
@critical IMPORTANTE: Esta verificação deve corresponder à validação no contrato inteligente
para evitar chamadas para contratos inexistentes
*/
const chainSupported =
chainId in chainsToContracts && chainsToContracts[chainId]?.nftMarketplace !== undefined
return (
<div className="min-h-screen bg-zinc-50 flex flex-col">
<main className="flex-1 container mx-auto px-4 py-8">
<div className="max-w-4xl mx-auto">
<h1 className="text-3xl font-bold mb-6 text-gray-800">
Liste seu NFT para Venda
</h1>
{/* Status de Conexão */}
{!account.isConnected ? (
<div className="p-8 bg-white rounded-xl shadow-sm border border-zinc-200 text-center">
<p className="text-lg text-zinc-600 mb-4">
Conecte sua carteira para listar seu NFT
</p>
<div className="flex justify-center">
<ConnectButton />
</div>
</div>
) :
/* Validação de Rede */
!chainSupported ? (
<div className="p-8 bg-white rounded-xl shadow-sm border border-zinc-200 text-center">
<p className="text-lg text-red-600 mb-4">
A rede atual não é suportada. Por favor, mude para uma rede suportada.
</p>
<div className="flex justify-center">
<ConnectButton />
</div>
</div>
) : (
<ListNftForm />
)}
</div>
</main>

<footer className="bg-white border-t border-zinc-200 py-4">
<div className="container mx-auto px-4">
<p className="text-center text-zinc-500 text-sm">
Marketplace de NFTs • Desenvolvido com Next.js, Wagmi e Rainbow Kit
</p>
</div>
</footer>
</div> )
}