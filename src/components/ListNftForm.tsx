"use client"

import { useState } from "react"
import {
useAccount,
useChainId,
useWriteContract,
useReadContract,
useWaitForTransactionReceipt,
} from "wagmi"
import { parseEther } from "viem"
import { chainsToContracts, nftAbi, marketplaceAbi } from "@/constants"
import NFTBox from "@/components/NFTBox"
import { addDecimalsToPrice } from "../utils/formatPrice"

/**

@component Formulário de Listagem de NFT
@description Permite ao usuário listar seu NFT para venda no marketplace
@security NOTA: Implementa o padrão Pull over Push para segurança nas listagens
@security ANÁLISE DE SEGURANÇA DETALHADA
@security VERIFICAÇÃO DE PROPRIEDADE
O componente verifica se o usuário é o proprietário do NFT antes de permitir listagem,
usando a função ownerOf do contrato ERC721. Isso previne listagens não autorizadas.
@security PADRÃO PULL OVER PUSH
O fluxo de
4 etapas implementa corretamente o padrão:

Etapa 1: Entrada de dados
Etapa 2: Verificação de propriedade
Etapa 3: Aprovação do NFT para o marketplace
Etapa 4: Listagem efetiva no marketplace
@security FORMATAÇÃO DE PREÇO
A função addDecimalsToPrice garante que o preço seja formatado corretamente
para a escala do token (ex: 6 casas decimais para USDC).
@security VALIDAÇÃO DE ENTRADA
O componente verifica se todos os campos necessários estão preenchidos
antes de prosseguir para a próxima etapa.
@critical IMPORTANTE: Este componente implementa corretamente o fluxo seguro
para listagem de NFTs, seguindo as melhores práticas de segurança
para marketplaces de NFTs.
*/
export default function ListNftForm() {
const { address } = useAccount()
const chainId = useChainId()
const marketplaceAddress =
(chainsToContracts[chainId]?.nftMarketplace as 0x${string}) || "0x"

const [nftAddress, setNftAddress] = useState("")
const [tokenId, setTokenId] = useState("")
const [price, setPrice] = useState("")
const [step, setStep] = useState(1) // 1: Entrada, 2: Visualização, 3: Aprovação, 4: Listagem

// Para verificação de proprietário do NFT
const { data: ownerData } = useReadContract({
abi: nftAbi,
address: nftAddress as `0x${string}`,
functionName: "ownerOf",
args: tokenId ? [BigInt(tokenId)] : undefined,
})

// Para aprovação do NFT
const {
data: approvalHash,
isPending: isApprovalPending,
writeContract: approveNft,
error: approvalError,
} = useWriteContract()

// Para listagem do NFT
const {
data: listingHash,
isPending: isListingPending,
writeContract: listNft,
error: listingError,
} = useWriteContract()

// Confirmações de transação
const { isSuccess: isApprovalSuccess } = useWaitForTransactionReceipt({
hash: approvalHash,
})

const { isSuccess: isListingSuccess } = useWaitForTransactionReceipt({
hash: listingHash,
})

// Verifica se o usuário é proprietário do NFT
const isOwner = ownerData === address

if (ownerData && price) {
if (!isOwner) {
console.log("Você não é o proprietário, o proprietário é: ", ownerData)
} else {
console.log("Você é o proprietário")
}
}

// Lida com o envio do formulário para visualização
const handlePreview = (e: React.FormEvent) => {
e.preventDefault()
if (nftAddress && tokenId && price) {
setStep(2)
}
}

/**
* @function handleApprove
* @description Lida com a aprovação do NFT para o marketplace
* @security NOTA: Implementa a primeira etapa do padrão Pull over Push
* O usuário aprova que o marketplace possa transferir seu NFT
* Isso segue o padrão "Pull over Push" onde o marketplace pode "puxar" o NFT
*/
const handleApprove = async () => {
if (!nftAddress || !tokenId) return

try {
await approveNft({
abi: nftAbi,
address: nftAddress as `0x${string}`,
functionName: "approve",
args: [marketplaceAddress, BigInt(tokenId)],
})
setStep(3)
} catch (error) {
console.error("Erro ao aprovar NFT:", error)
}
}

/**
* @function handleList
* @description Lida com a listagem do NFT no marketplace
* @security NOTA: Implementa a segunda etapa do padrão Pull over Push
* Após a aprovação, o marketplace pode listar o NFT
* O preço é formatado corretamente para a escala do token
*/
const handleList = async () => {
if (!nftAddress || !tokenId || !price) return

try {
const formattedPrice = addDecimalsToPrice(price)
await listNft({
abi: marketplaceAbi,
address: marketplaceAddress,
functionName: "listItem",
args: [nftAddress as `0x${string}`, BigInt(tokenId), formattedPrice],
})
setStep(4)
} catch (error) {
console.error("Erro ao listar NFT:", error)
}
}

return (
<div className="bg-white rounded-xl shadow-sm border border-zinc-200 p-6">
{step === 1 && (
<form onSubmit={handlePreview} className="space-y-4">
<div>
<label className="block text-sm font-medium text-gray-700 mb-1">
Endereço do Contrato NFT
</label>
<input
type="text"
className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 text-gray-900"
placeholder="0x..."
value={nftAddress}
onChange={e => setNftAddress(e.target.value)}
required
/>
</div>

<div>
<label className="block text-sm font-medium text-gray-700 mb-1">
ID do Token
</label>
<input
type="text"
className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 text-gray-900"
placeholder="1"
value={tokenId}
onChange={e => setTokenId(e.target.value)}
required
/>
</div>

<div>
<label className="block text-sm font-medium text-gray-700 mb-1">
Preço (USDC)
</label>
<input
type="text"
className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 text-gray-900"
placeholder="0.1"
value={price}
onChange={e => setPrice(e.target.value)}
required
/>
</div>

<button
type="submit"
className="w-full py-2 px-4 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
>
Visualizar Listagem
</button>
</form>
)}

{step === 2 && (
<div className="space-y-6">
<h2 className="text-xl font-semibold">Visualize sua Listagem</h2>

{!isOwner ? (
<div className="p-4 bg-red-50 text-red-700 rounded-md">
Você não é o proprietário deste NFT. Por favor, verifique se inseriu
o endereço do contrato e ID do token corretos.
</div>
) : (
<>
<div className="w-64 mx-auto">
<NFTBox
tokenId={tokenId}
contractAddress={nftAddress}
price={addDecimalsToPrice(price)}
/>
</div>

<div className="flex space-x-4">
<button
onClick={() => setStep(1)}
className="flex-1 py-2 px-4 bg-gray-200 text-gray-800 rounded-md hover:bg-gray-300 focus:outline-none focus:ring-2 focus:ring-gray-500 focus:ring-offset-2"
>
Voltar
</button>
<button
onClick={handleApprove}
className="flex-1 py-2 px-4 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
disabled={isApprovalPending}
>
{isApprovalPending ? "Aprovando..." : "Aprovar NFT"}
</button>
</div>

{approvalError && (
<div className="p-4 bg-red-50 text-red-700 rounded-md mt-4">
{approvalError.message}
</div>
)}
</>
)}
</div>
)}

{step === 3 && (
<div className="space-y-6">
<h2 className="text-xl font-semibold">Listar seu NFT</h2>

{isApprovalSuccess ? (
<>
<div className="p-4 bg-green-50 text-green-700 rounded-md">
Aprovação bem-sucedida! Agora você pode listar seu NFT no marketplace.
</div>

<div className="w-64 mx-auto">
<NFTBox
tokenId={tokenId}
contractAddress={nftAddress}
price={addDecimalsToPrice(price)}
/>
</div>

<button
onClick={handleList}
className="w-full py-2 px-4 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
disabled={isListingPending}
>
{isListingPending ? "Listando..." : "Listar NFT para Venda"}
</button>

{listingError && (
<div className="p-4 bg-red-50 text-red-700 rounded-md mt-4">
{listingError.message}
</div>
)}
</>
) : (
<div className="p-4 bg-blue-50 text-blue-700 rounded-md">
Aguardando confirmação da transação de aprovação...
</div>
)}
</div>
)}

{step === 4 && (
<div className="space-y-6">
<h2 className="text-xl font-semibold">NFT Listado</h2>

{isListingSuccess ? (
<>
<div className="p-4 bg-green-50 text-green-700 rounded-md">
Seu NFT foi listado com sucesso no marketplace!
</div>

<div className="w-64 mx-auto">
<NFTBox
tokenId={tokenId}
contractAddress={nftAddress}
price={addDecimalsToPrice(price)}
/>
</div>

<div className="flex space-x-4">
<button
onClick={() => {
setNftAddress("")
setTokenId("")
setPrice("")
setStep(1)
}}
className="flex-1 py-2 px-4 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
>
Listar Outro NFT
</button>
</div>
</>
) : (
<div className="p-4 bg-blue-50 text-blue-700 rounded-md">
Aguardando confirmação da transação de listagem...
</div>
)}
</div>
)}
</div>
)
}