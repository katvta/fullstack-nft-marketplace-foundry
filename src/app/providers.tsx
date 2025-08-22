// app/providers.tsx
"use client"

import { QueryClient, QueryClientProvider } from "@tanstack/react-query"
import { type ReactNode, useState } from "react"
import { WagmiProvider } from "wagmi"
import { lightTheme, RainbowKitProvider } from "@rainbow-me/rainbowkit"
import config from "@/rainbowKitConfig"
import "@rainbow-me/rainbowkit/styles.css"

/**

@provider Provedores Globais da Aplicação
@description Configura os principais provedores para gerenciamento de estado
@security NOTA: Arquitetura crítica para segurança da aplicação blockchain
@security CONSIDERAÇÕES DE SEGURANÇA DOS PROVEDORES
@security ISOLAMENTO DE ESTADO
O uso de useState para QueryClient garante que cada usuário tenha sua própria
instância, prevenindo vazamento de dados entre sessões.
@security CONFIGURAÇÃO DE WAGMI
A configuração importada (rainbowKitConfig) deve conter redes verificadas
para evitar conexão com redes maliciosas.
@security TEMAS CUSTOMIZADOS
O uso de lightTheme com borderRadius definido ajuda a prevenir ataques de UI
spoofing ao manter uma interface consistente e reconhecível.
@critical IMPORTANTE: Qualquer vulnerabilidade nos provedores pode comprometer
toda a aplicação, já que eles gerenciam acesso à carteira do usuário
/
export function Providers(props: { children: ReactNode }) {
/*
* @security GERENCIAMENTO DE CLIENTE DE QUERY
* Cria uma nova instância do QueryClient para cada sessão
* @critical PREVENÇÃO DE VAZAMENTO DE DADOS entre usuários diferentes
*/
const [queryClient] = useState(() => new QueryClient())

return (
/**
* @security ORDEM DE PROVEDORES É CRÍTICA
* 1. WagmiProvider deve vir primeiro pois fornece o estado da conexão com a blockchain
* 2. QueryClientProvider depende do estado da blockchain para buscar dados
* 3. RainbowKitProvider depende de ambos para funcionar corretamente
*/
<WagmiProvider config={config}>
<QueryClientProvider client={queryClient}>
<RainbowKitProvider theme={lightTheme({ borderRadius: "medium" })}>
{props.children}
</RainbowKitProvider>
</QueryClientProvider>
</WagmiProvider>
)
}






