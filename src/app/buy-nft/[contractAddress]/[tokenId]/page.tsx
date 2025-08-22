// app/buy-nft/[contractAddress]/[tokenId]/page.tsx
"use client"

import { useState, useEffect } from "react"
import { useParams, useRouter } from "next/navigation"
import {
    useAccount,
    useChainId,
    useWriteContract,
    useReadContract,
    useWaitForTransactionReceipt,
} from "wagmi"
import { ConnectButton } from "@rainbow-me/rainbowkit"
import { chainsToContracts, erc20Abi, marketplaceAbi } from "@/constants"
import NFTBox from "@/components/NFTBox"

/**
 * @page Página de Compra de NFT
 * @description Página que permite ao usuário comprar um NFT listado no marketplace
 * @security NOTA: Implementa o padrão Pull over Push para segurança nas transferências de tokens
 */
export default function BuyNftPage() {
    const router = useRouter()
    const { contractAddress, tokenId } = useParams() as {
        contractAddress: string
        tokenId: string
    }
    const { address } = useAccount()
    const chainId = useChainId()

    // Obtém os endereços do marketplace e do token de pagamento (USDC) para a rede atual
    const marketplaceAddress =
        (chainsToContracts[chainId]?.nftMarketplace as `0x${string}`) || "0x"
    const usdcAddress = (chainsToContracts[chainId]?.usdc as `0x${string}`) || "0x"

    // Estado que controla o fluxo de compra (1: Visualização, 2: Aprovação, 3: Compra)
    const [step, setStep] = useState(1)

    /**
     * @interface Listing
     * @description Estrutura que representa uma listagem no marketplace
     * @property {bigint} price - Preço da listagem em unidades menores (wei)
     * @property {string} seller - Endereço do vendedor
     */
    interface Listing {
        price: bigint
        seller: string
    }

    // Obtém os detalhes da listagem do NFT
    const { data: listingData, isLoading: isListingLoading } = useReadContract({
        abi: marketplaceAbi,
        address: marketplaceAddress,
        functionName: "getListing",
        args: [contractAddress as `0x${string}`, BigInt(tokenId)],
    })

    // Destrutura os dados da listagem se estiverem disponíveis
    const listing = listingData as Listing | undefined
    const price = listing ? listing.price.toString() : "0"
    const seller = listing ? listing.seller : undefined

    // Hook para aprovação do token de pagamento (USDC)
    const {
        data: approvalHash,
        isPending: isApprovalPending,
        writeContract: approveToken,
        error: approvalError,
    } = useWriteContract()

    // Hook para compra do NFT
    const {
        data: purchaseHash,
        isPending: isPurchasePending,
        writeContract: buyNft,
        error: purchaseError,
    } = useWriteContract()

    // Monitora o recebimento das transações
    const { isSuccess: isApprovalSuccess } = useWaitForTransactionReceipt({
        hash: approvalHash,
    })

    const { isSuccess: isPurchaseSuccess } = useWaitForTransactionReceipt({
        hash: purchaseHash,
    })

    // Verifica se o NFT está realmente listado (preço > 0)
    const isListed = price && BigInt(price) > BigInt(0)

    /**
     * @function handleApprove
     * @description Lida com a aprovação do token de pagamento para o marketplace
     * @security NOTA: Implementa a primeira etapa do padrão Pull over Push
     *         O usuário aprova que o marketplace possa gastar uma quantidade específica de USDC
     *         Isso segue o padrão "Pull over Push" onde o usuário autoriza uma retirada futura
     */
    const handleApprove = async () => {
        if (!price) return

        try {
            await approveToken({
                abi: erc20Abi,
                address: usdcAddress,
                functionName: "approve",
                args: [marketplaceAddress, BigInt(price)],
            })
            setStep(2)
        } catch (error) {
            console.error("Erro ao aprovar token:", error)
        }
    }

    /**
     * @function handleBuy
     * @description Lida com a compra do NFT
     * @security NOTA: Implementa o padrão Pull over Push
     *         O marketplace não transfere diretamente os fundos para o vendedor
     *         Em vez disso, ele registra os proceeds para que o vendedor possa "puxá-los" (pull)
     *         Isso evita que problemas de transferência travem todo o sistema
     */
    const handleBuy = async () => {
        try {
            await buyNft({
                abi: marketplaceAbi,
                address: marketplaceAddress,
                functionName: "buyItem",
                args: [contractAddress as `0x${string}`, BigInt(tokenId)],
            })
            setStep(3)
        } catch (error) {
            console.error("Erro ao comprar NFT:", error)
        }
    }

    // Redireciona para a página inicial após a compra ser bem-sucedida
    useEffect(() => {
        if (step === 3 && isPurchaseSuccess) {
            const timer = setTimeout(() => {
                router.push("/")
            }, 5000)

            return () => clearTimeout(timer)
        }
    }, [step, isPurchaseSuccess, router])

    // Verifica se o usuário atual é o vendedor
    const isSeller = seller === address

    // Verifica se a rede atual é suportada
    const chainSupported =
        chainId in chainsToContracts && chainsToContracts[chainId]?.nftMarketplace !== undefined

    return (
        <div className="min-h-screen bg-zinc-50 flex flex-col">
            <main className="flex-1 container mx-auto px-4 py-8">
                <div className="max-w-4xl mx-auto">
                    <h1 className="text-3xl font-bold mb-6 text-gray-700">Comprar NFT</h1>

                    {/* Caso 1: Usuário não conectou carteira */}
                    {!address ? (
                        <div className="p-8 bg-white rounded-xl shadow-sm border border-zinc-200 text-center">
                            <p className="text-lg text-zinc-600 mb-4">
                                Conecte sua carteira para comprar este NFT
                            </p>
                            <div className="flex justify-center">
                                <ConnectButton />
                            </div>
                        </div>
                    ) : 
                    /* Caso 2: Rede não suportada */
                    !chainSupported ? (
                        <div className="p-8 bg-white rounded-xl shadow-sm border border-zinc-200 text-center">
                            <p className="text-lg text-red-600 mb-4">
                                A rede atual não é suportada. Por favor, mude para uma rede suportada.
                            </p>
                            <div className="flex justify-center">
                                <ConnectButton />
                            </div>
                        </div>
                    ) : 
                    /* Caso 3: Carregando detalhes do NFT */
                    isListingLoading ? (
                        <div className="p-8 bg-white rounded-xl shadow-sm border border-zinc-200 text-center">
                            <p className="text-lg text-zinc-600">Carregando detalhes do NFT...</p>
                        </div>
                    ) : 
                    /* Caso 4: NFT não está listado */
                    !isListed ? (
                        <div className="p-8 bg-white rounded-xl shadow-sm border border-zinc-200 text-center">
                            <p className="text-lg text-red-600 mb-4">
                                Este NFT não está atualmente listado para venda.
                            </p>
                            <button
                                onClick={() => router.push("/")}
                                className="py-2 px-4 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:outline-none"
                            >
                                Voltar para Página Inicial
                            </button>
                        </div>
                    ) : 
                    /* Caso 5: Usuário é o vendedor */
                    isSeller ? (
                        <div className="p-8 bg-white rounded-xl shadow-sm border border-zinc-200 text-center">
                            <p className="text-lg text-orange-600 mb-4">
                                Você é o vendedor deste NFT.
                            </p>
                            <button
                                onClick={() => router.push("/")}
                                className="py-2 px-4 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:outline-none"
                            >
                                Voltar para Página Inicial
                            </button>
                        </div>
                    ) : 
                    /* Caso 6: Fluxo normal de compra */
                    (
                        <div className="bg-white rounded-xl shadow-sm border border-zinc-200 p-6">
                            {/* Etapa 1: Visualização */}
                            {step === 1 && (
                                <div className="space-y-6">
                                    <h2 className="text-xl font-semibold">Detalhes do NFT</h2>

                                    <div className="flex flex-col md:flex-row gap-8">
                                        <div className="md:w-1/3">
                                            <NFTBox
                                                tokenId={tokenId}
                                                contractAddress={contractAddress}
                                                price={price}
                                            />
                                        </div>

                                        <div className="md:w-2/3 space-y-4">
                                            <div>
                                                <h3 className="text-sm font-medium text-gray-500">
                                                    Endereço do Contrato
                                                </h3>
                                                <p className="mt-1 text-sm text-gray-900 break-all">
                                                    {contractAddress}
                                                </p>
                                            </div>

                                            <div>
                                                <h3 className="text-sm font-medium text-gray-500">
                                                    ID do Token
                                                </h3>
                                                <p className="mt-1 text-sm text-gray-900">
                                                    {tokenId}
                                                </p>
                                            </div>

                                            <div>
                                                <h3 className="text-sm font-medium text-gray-500">
                                                    Vendedor
                                                </h3>
                                                <p className="mt-1 text-sm text-gray-900 break-all">
                                                    {seller}
                                                </p>
                                            </div>

                                            <div className="pt-4">
                                                <button
                                                    onClick={handleApprove}
                                                    className="w-full py-3 px-4 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
                                                    disabled={isApprovalPending}
                                                >
                                                    {isApprovalPending
                                                        ? "Aprovando..."
                                                        : "Aprovar Token de Pagamento"}
                                                </button>

                                                {approvalError && (
                                                    <div className="p-4 bg-red-50 text-red-700 rounded-md mt-4">
                                                        {approvalError.message}
                                                    </div>
                                                )}
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            )}

                            {/* Etapa 2: Aprovação */}
                            {step === 2 && (
                                <div className="space-y-6">
                                    <h2 className="text-xl font-semibold">Concluir Compra</h2>

                                    {isApprovalSuccess ? (
                                        <>
                                            <div className="p-4 bg-green-50 text-green-700 rounded-md">
                                                Token de pagamento aprovado! Agora você pode concluir a compra.
                                            </div>

                                            <div className="flex flex-col md:flex-row gap-8">
                                                <div className="md:w-1/3">
                                                    <NFTBox
                                                        tokenId={tokenId}
                                                        contractAddress={contractAddress}
                                                        price={price}
                                                    />
                                                </div>

                                                <div className="md:w-2/3 space-y-4">
                                                    <button
                                                        onClick={handleBuy}
                                                        className="w-full py-3 px-4 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
                                                        disabled={isPurchasePending}
                                                    >
                                                        {isPurchasePending
                                                            ? "Processando..."
                                                            : "Comprar Agora"}
                                                    </button>

                                                    {purchaseError && (
                                                        <div className="p-4 bg-red-50 text-red-700 rounded-md mt-4">
                                                            {purchaseError.message}
                                                        </div>
                                                    )}
                                                </div>
                                            </div>
                                        </>
                                    ) : (
                                        <div className="p-4 bg-blue-50 text-blue-700 rounded-md">
                                            Aguardando confirmação da transação de aprovação...
                                        </div>
                                    )}
                                </div>
                            )}

                            {/* Etapa 3: Compra concluída */}
                            {step === 3 && (
                                <div className="space-y-6">
                                    <h2 className="text-xl font-semibold">Compra Concluída</h2>

                                    {isPurchaseSuccess ? (
                                        <>
                                            <div className="p-4 bg-green-50 text-green-700 rounded-md">
                                                Parabéns! Você comprou este NFT com sucesso. Você será redirecionado 
                                                para a página inicial em alguns segundos.
                                            </div>

                                            <div className="mx-auto w-64">
                                                <NFTBox
                                                    tokenId={tokenId}
                                                    contractAddress={contractAddress}
                                                    price={price}
                                                />
                                            </div>
                                        </>
                                    ) : (
                                        <div className="p-4 bg-blue-50 text-blue-700 rounded-md">
                                            Aguardando confirmação da transação de compra...
                                        </div>
                                    )}
                                </div>
                            )}
                        </div>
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
        </div>
    )
}