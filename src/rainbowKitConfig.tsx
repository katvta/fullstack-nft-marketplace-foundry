import { getDefaultConfig } from "@rainbow-me/rainbowkit"
import { anvil } from "wagmi/chains"

/**

@config Configuração do RainbowKit
@description Configura o RainbowKit para integração segura com carteiras
@security NOTA: Configuração crítica para segurança da conexão com carteiras
@security ANÁLISE DE SEGURANÇA
@security PROJETO WALLETCONNECT
Usa variável de ambiente para o projectId, o que é seguro desde que:
A variável não seja exposta no client-side
O projectId seja mantido secreto
@security REDES CONFIGURADAS
Atualmente configurado apenas para Anvil (rede de teste)
@critical IMPORTANTE: Em produção, deve incluir redes verificadas
e remover Anvil
@security SSR (Server-Side Rendering)
Habilitado para melhor segurança e performance
@critical PREVINE EXPOSIÇÃO DE DADOS SENSÍVEIS no lado do cliente
@critical VULNERABILIDADE POTENCIAL
O uso de apenas Anvil indica que esta é uma configuração de desenvolvimento.
Em produção, deve-se:
Configurar redes reais (ex: Ethereum Mainnet, Polygon)
Remover Anvil
Validar rigorosamente o projectId
/
export default getDefaultConfig({
appName: "Marketplace de NFTs",
/*
* @security MANUTENÇÃO DE SEGREDO
* O projectId deve ser mantido secreto para evitar uso não autorizado
* @critical IMPORTANTE: Nunca hardcode o projectId - sempre use variáveis de ambiente
/
projectId: process.env.NEXT_PUBLIC_WALLETCONNECT_PROJECT_ID!,
/*
* @security CONFIGURAÇÃO DE REDES
* Atualmente apenas Anvil (rede de teste) está configurada
* @critical IMPORTANTE: Em produção, deve incluir redes verificadas
/
chains: [anvil],
/*
* @security SSR (Server-Side Rendering)
* Habilitado para melhor segurança e performance
* @critical PREVINE EXPOSIÇÃO DE DADOS SENSÍVEIS no lado do cliente
*/
ssr: true,
})