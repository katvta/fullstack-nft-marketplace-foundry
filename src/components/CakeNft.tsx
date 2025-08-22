"use client"

import { useState, useMemo, useEffect } from "react"
import { RiCakeLine } from "react-icons/ri"
import {
useChainId,
useWriteContract,
useAccount,
useWaitForTransactionReceipt,
useReadContract,
} from "wagmi"
import { cakeAbi, chainsToContracts } from "@/constants"
import { CgSpinner } from "react-icons/cg"
import { InputForm } from "./ui/InputField"

interface NFTContractFormProps {
// Se você quiser passar um endereço de contrato diretamente (opcional)
contractAddress?: 0x${string}
}

/**

@component Formulário do Contrato Cake NFT
@description Permite aos usuários cunhar (mintar) novos NFTs de bolo e visualizar NFTs existentes
@security NOTA: Implementa padrões de segurança básicos para interação com contratos inteligentes
@security ANÁLISE DE SEGURANÇA
@security VALIDAÇÃO DE PROPRIEDADE
O componente não verifica se o usuário é o proprietário do NFT antes de exibir metadados.
Isso não é crítico para visualização, mas seria importante para ações sensíveis.
@security LEITURA DE METADADOS
O componente busca metadados de forma assíncrona após obter o tokenURI.
@critical IMPORTANTE: A origem dos metadados (IPFS/HTTP) deve ser confiável para
evitar ataques de injeção de conteúdo malicioso.
@security PERSISTÊNCIA DE ESTADO
O tokenId é persistido no localStorage - isso é seguro pois não contém dados sensíveis.
@security TRATAMENTO DE ERROS
O componente tem tratamento básico de erros para operações de contrato,
mas não fornece feedback detalhado ao usuário sobre falhas específicas.
@critical VULNERABILIDADE POTENCIAL
O componente não valida se o tokenURI retornado pelo contrato é um URI seguro.
Um contrato malicioso poderia retornar URIs que apontam para conteúdo malicioso.
Recomenda-se adicionar validação de URI antes de buscar metadados.
*/
export default function NFTContractForm({ contractAddress }: NFTContractFormProps) {
const account = useAccount()
const chainId = useChainId()

/**
* @security CONFIGURAÇÃO DE CONTRATO
* Determina o endereço do contrato CakeNFT com base na rede atual ou endereço fornecido
* @critical IMPORTANTE: Esta lógica deve corresponder à validação no contrato inteligente
*/
const cakeContractAddress = useMemo(() => {
if (contractAddress) return contractAddress
return (chainsToContracts[chainId]?.cakeNft as `0x${string}`) || null
}, [chainId, contractAddress])

const [tokenId, setTokenId] = useState("")
const [myTokenIds, setMyTokenIds] = useState<string[]>([])
const [nftImageUrl, setNftImageUrl] = useState<string | null>(null)
const [lastMintedTokenId, setLastMintedTokenId] = useState<string | null>(null)

// Contrato de escrita para assar um bolo (cunhar NFT)
const {
data: bakeCakeHash,
isPending: isBakePending,
error: bakeCakeError,
writeContractAsync: writeBakeCakeAsync,
} = useWriteContract()

// Confirmação de transação para assar bolo
const {
isLoading: isBakeConfirming,
isSuccess: isBakeConfirmed,
isError: isBakeError,
data: dataFromBakeReceipt,
} = useWaitForTransactionReceipt({
confirmations: 1,
hash: bakeCakeHash,
})

// Leitura do contrato para tokenURI
const {
data: tokenURIData,
isLoading: isTokenURILoading,
error: tokenURIError,
} = useReadContract({
abi: cakeAbi,
address: cakeContractAddress as `0x${string}`,
functionName: "tokenURI",
args: [tokenId ? BigInt(tokenId) : undefined],
query: {
enabled: !!tokenId,
},
})

/**
* @function handleBakeCake
* @description Lida com a cunhagem (mint) de um novo NFT de bolo
* @security NOTA: Implementa chamada segura ao contrato usando writeContractAsync
*/
async function handleBakeCake() {
try {
const txHash = await writeBakeCakeAsync({
abi: cakeAbi,
address: cakeContractAddress as `0x${string}`,
functionName: "bakeCake",
args: [],
})
console.log("Transação de assar bolo submetida:", txHash)
} catch (error) {
console.error("Erro ao assar bolo:", error)
}
}

/**
* @function fetchMyNFTs
* @description Busca todos os NFTs pertencentes a esta carteira
* @security NOTA: Implementação mockada - deve ser substituída por lógica real
*/
async function fetchMyNFTs() {
console.log("Buscando NFTs para o endereço:", account.address)
// Implementação mockada - deve ser substituída pela lógica real
setMyTokenIds(["Implementação de exemplo - Substituir pela lógica real de busca de NFTs"])
}

// Efeito para processar dados do tokenURI quando mudar
useEffect(() => {
if (tokenURIData && !isTokenURILoading) {
const fetchMetadata = async () => {
try {
// Manipula URIs HTTP e IPFS
const uri = tokenURIData as string
let url = uri

const response = await fetch(url)
const metadata = await response.json()

// Obtém URL da imagem dos metadados
let imageUrl = metadata.image

setNftImageUrl(imageUrl)
} catch (error) {
console.error("Erro ao buscar metadados:", error)
}
}

fetchMetadata()
}
}, [tokenURIData, isTokenURILoading])

// Efeito para persistir valores de entrada no localStorage
useEffect(() => {
const savedTokenId = localStorage.getItem("nftTokenId")
if (savedTokenId) setTokenId(savedTokenId)
}, [])

useEffect(() => {
localStorage.setItem("nftTokenId", tokenId)
}, [tokenId])

// Efeito para rastrear o NFT cunhado a partir do recibo da transação
useEffect(() => {
console.dir(dataFromBakeReceipt)
if (isBakeConfirmed && bakeCakeHash) {
const hexTokenIdFromReceipt = dataFromBakeReceipt.logs[1].topics[1]
const intTokenIdFromReceipt = parseInt(hexTokenIdFromReceipt!, 16)
setLastMintedTokenId(`TokenID: ${intTokenIdFromReceipt}`)
}
}, [isBakeConfirmed, bakeCakeHash])

// Função auxiliar para conteúdo do botão
function getBakeCakeButtonContent() {
if (isBakePending)
return (
<div className="flex items-center justify-center gap-2 w-full">
<CgSpinner className="animate-spin" size={20} />
<span>Confirmando na carteira...</span>
</div>
)
if (isBakeConfirming)
return (
<div className="flex items-center justify-center gap-2 w-full">
<CgSpinner className="animate-spin" size={20} />
<span>Assando seu NFT de bolo...</span>
</div>
)
if (bakeCakeError || isBakeError) {
console.log(bakeCakeError)
return (
<div className="flex items-center justify-center gap-2 w-full">
<span>Erro ao assar bolo, veja o console.</span>
</div>
)
}
if (isBakeConfirmed) {
return "NFT de bolo assado com sucesso!"
}
return (
<div className="flex items-center justify-center gap-2">
<RiCakeLine size={20} />
<span>Assar um NFT de Bolo</span>
</div>
)
}

return (
<div className="max-w-2xl min-w-full xl:min-w-lg w-full lg:mx-auto p-6 flex flex-col gap-6 bg-white rounded-xl ring-[4px] border-2 border-pink-500 ring-pink-500/25">
<div className="flex items-center justify-between">
<h2 className="text-xl font-semibold text-zinc-900">Cake NFT Bakery</h2>
</div>

<div className="space-y-6">
<div className="bg-white border border-zinc-300 rounded-lg p-4">
<h3 className="text-sm font-medium text-zinc-900 mb-3">Assar um Novo NFT de Bolo</h3>

<button
className="cursor-pointer flex items-center justify-center w-full py-3 rounded-[9px] text-white transition-colors font-semibold relative border bg-pink-500 hover:bg-pink-600 border-pink-500"
onClick={handleBakeCake}
disabled={isBakePending || isBakeConfirming}
>
{/* Gradiente */}
<div className="absolute w-full inset-0 bg-gradient-to-b from-white/25 via-80% to-transparent mix-blend-overlay z-10 rounded-lg" />
{/* Sombra interna */}
<div className="absolute w-full inset-0 mix-blend-overlay z-10 inner-shadow rounded-lg" />
{/* Borda interna branca */}
<div className="absolute w-full inset-0 mix-blend-overlay z-10 border-[1.5px] border-white/20 rounded-lg" />
{getBakeCakeButtonContent()}
</button>

{lastMintedTokenId && (
<div className="mt-4 p-3 bg-green-50 border border-green-200 rounded-lg">
<p className="text-sm text-green-700">
<span className="font-medium">Cunhagem bem-sucedida!</span>
<br />
{lastMintedTokenId}
</p>
</div>
)}
</div>

{/* Seção 3: Mostrar NFT por tokenId */}
<div className="bg-white border border-zinc-300 rounded-lg p-4">
<h3 className="text-sm font-medium text-zinc-900 mb-3">Visualizar um NFT</h3>

<div className="flex gap-3">
<div className="flex-grow">
<InputForm
label="Token ID"
placeholder="Digite o ID do token"
value={tokenId}
onChange={e => setTokenId(e.target.value)}
/>
</div>
</div>

{nftImageUrl && (
<div className="mt-4">
<div className="overflow-hidden rounded-lg border border-zinc-200">
<img
src={nftImageUrl}
alt={`NFT #${tokenId}`}
className="w-full h-auto max-h-96 object-contain bg-zinc-50"
onError={() => {
console.error("Erro ao carregar imagem do NFT")
}}
/>
</div>
<p className="text-sm text-zinc-500 mt-2 text-center">
NFT #{tokenId}
</p>
</div>
)}

{tokenURIError && (
<div className="mt-4 p-3 bg-red-50 border border-red-200 rounded-lg">
<p className="text-sm text-red-700">
<span className="font-medium">Erro:</span> Não foi possível encontrar NFT com este ID de token
</p>
</div>
)}
</div>
</div>
</div>
)
}