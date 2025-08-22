// app/page.tsx
"use client"

import { useState } from "react"
import CakeNft from "@/components/CakeNft"
import { useAccount, useChainId } from "wagmi"
import { ConnectButton } from "@rainbow-me/rainbowkit"
import { RiCakeLine } from "react-icons/ri"
import { chainsToContracts } from "@/constants"

/**

@page Página Inicial do Cake NFT
@description Interface principal para interação com o contrato Cake NFT
@security NOTA: Implementa verificação básica de rede e conexão de carteira
*/
export default function Home() {
const account = useAccount()
const chainId = useChainId()
/**
@security VALIDAÇÃO DE REDE
Verifica se a rede atual é suportada comparando com o mapeamento chainsToContracts
@critical IMPORTANTE: Esta verificação deve ser refletida no contrato inteligente também
para evitar que usuários tentem interagir com redes não suportadas
*/
const chainSupported =
chainId in chainsToContracts && chainsToContracts[chainId]?.cakeNft !== undefined
return (
<div className="min-h-screen bg-zinc-50 flex flex-col">
<main className="flex-1 container mx-auto px-4 py-8">
<div className="max-w-4xl mx-auto">
{/* Status de Conexão /}
{!account.isConnected ? (
<div className="p-8 bg-white rounded-xl shadow-sm border border-zinc-200 text-center">
<p className="text-lg text-zinc-600 mb-4">
Conecte sua carteira para interagir com o contrato Cake NFT
</p>
<div className="flex justify-center">
<ConnectButton />
</div>
</div>
) :
/ Validação de Rede */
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
<CakeNft />
)}
</div>
</main>
<footer className="bg-white border-t border-zinc-200 py-4">
<div className="container mx-auto px-4">
<p className="text-center text-zinc-500 text-sm">
Cake NFT Bakery • Desenvolvido com Next.js, Wagmi e Rainbow Kit
</p>
</div>
</footer>
</div> )
}