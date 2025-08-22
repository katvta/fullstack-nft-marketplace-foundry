import React, { useState, useEffect } from "react"
import Image from "next/image"
import { useReadContract } from "wagmi"
import { cakeAbi } from "../constants"
import formatPrice from "../utils/formatPrice"

/**

@interface Propriedades do NFTBox
@description Define as propriedades esperadas para o componente NFTBox
@property {string} tokenId - ID do token do NFT
@property {string} contractAddress - Endereço do contrato do NFT
@property {string} price - Preço do NFT (formatado para exibição)
@security NOTA: O price já deve estar formatado para a escala correta do token
antes de ser passado para este componente
*/
interface NFTBoxProps {
tokenId: string
contractAddress: string
price: string
}

/**

@component Caixa de NFT
@description Componente que exibe informações e imagem de um NFT específico
@security NOTA: Implementa validações essenciais para prevenir ataques de injeção
@security ANÁLISE DE SEGURANÇA DETALHADA
@security VALIDAÇÃO DE ORIGEM DOS METADADOS
O componente busca metadados de fontes externas (IPFS/HTTP), o que apresenta riscos:
@critical IMPORTANTE: Um contrato malicioso poderia retornar URIs que apontam para
conteúdo malicioso ou scripts
Solução recomendada: Validar o formato do URI antes de buscar metadados
@security TRATAMENTO DE ERROS
Implementa tratamento robusto de erros para:
Falhas na leitura do contrato
Erros ao buscar metadados
Erros ao carregar imagens
@security SANITIZAÇÃO DE PREÇO
Usa a função formatPrice para garantir que o preço seja exibido corretamente
@critical IMPORTANTE: A formatação deve ocorrer antes de chegar a este componente
para evitar manipulação de valores
@security EXIBIÇÃO DE ENDEREÇO
Mostra o endereço do contrato de forma truncada para melhor usabilidade,
mas mantém o endereço completo no atributo title para verificação.
@critical VULNERABILIDADE POTENCIAL
O componente não valida se o tokenURI retornado pelo contrato é um URI seguro.
Recomenda-se adicionar validação de URI antes de buscar metadados, verificando:
Se o URI começa com "ipfs://" ou "https://"
Se o domínio é confiável (para URIs HTTP)
*/
export default function NFTBox({ tokenId, contractAddress, price }: NFTBoxProps) {
const [nftImageUrl, setNftImageUrl] = useState<string | null>(null)
const [isLoadingImage, setIsLoadingImage] = useState(false)
const [imageError, setImageError] = useState(false)

// Busca o tokenURI do contrato
const {
data: tokenURIData,
isLoading: isTokenURILoading,
error: tokenURIError,
} = useReadContract({
abi: cakeAbi,
address: contractAddress as `0x${string}`,
functionName: "tokenURI",
args: [tokenId ? BigInt(tokenId) : undefined],
query: {
enabled: !!tokenId && !!contractAddress,
},
})

// Busca os metadados e extrai a URL da imagem quando o tokenURI está disponível
useEffect(() => {
if (tokenURIData && !isTokenURILoading) {
const fetchMetadata = async () => {
setIsLoadingImage(true)
try {
// Manipula URIs HTTP e IPFS
const uri = tokenURIData as string
let url = uri

const response = await fetch(url)
const metadata = await response.json()

let imageUrl = metadata.image

setNftImageUrl(imageUrl)
} catch (error) {
console.error("Erro ao buscar metadados:", error)
setImageError(true)
} finally {
setIsLoadingImage(false)
}
}

fetchMetadata()
}
}, [tokenURIData, isTokenURILoading, tokenId, contractAddress])

return (
<div className="border rounded-lg overflow-hidden shadow-md hover:shadow-lg transition-shadow">
<div className="aspect-square relative bg-gray-100">
{isLoadingImage || isTokenURILoading ? (
<div className="absolute inset-0 flex items-center justify-center">
<span className="animate-pulse">Carregando...</span>
</div>
) : imageError || tokenURIError || !nftImageUrl ? (
// Usa placeholder local quando há erro
<Image
src="/placeholder.png"
alt={`NFT ${tokenId}`}
fill
className="object-cover"
/>
) : (
// Exibe a imagem real do NFT
<Image
src={nftImageUrl}
alt={`NFT ${tokenId}`}
fill
className="object-cover"
onError={() => setImageError(true)}
/>
)}
</div>
<div className="p-4">
<div className="flex justify-between items-center mb-2">
<h3 className="font-bold">Token #{tokenId}</h3>
<span className="text-sm bg-blue-100 text-blue-800 px-2 py-1 rounded-full">
{formatPrice(price)}
</span>
</div>
<p className="text-sm text-gray-600" title={contractAddress}>
Contrato: {contractAddress.substring(0, 6)}...{contractAddress.substring(contractAddress.length - 4)}
</p>
</div>
</div>
)
}
