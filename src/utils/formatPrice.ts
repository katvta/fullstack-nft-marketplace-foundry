export default function formatPrice(priceStr: string) {
try {
/**
* @security CONVERSÃO SEGURO DE PREÇO
* Usa BigInt para evitar problemas de precisão com números grandes
* @critical IMPORTANTE: Valores financeiros devem SEMPRE usar BigInt
* para evitar erros de arredondamento com números de ponto flutuante
*/
const bigIntPrice = BigInt(priceStr)

/**
* @security PADRÃO DE CASAS DECIMAIS
* Divide por 10^6 assumindo que o token tem 6 casas decimais (padrão USDC)
* @critical IMPORTANTE: Este valor deve corresponder à configuração do token
* usado no contrato inteligente para evitar erros de escala
*/
const whole = bigIntPrice / BigInt(10 ** 6)
const fraction = bigIntPrice % BigInt(10 ** 6)

// Converte para representação string com casas decimais apropriadas
const wholeStr = whole.toString()
let fractionStr = fraction.toString().padStart(6, "0")

// Remove zeros à direita da parte fracionária
const trimmedFraction = fractionStr.replace(/0+$/, "")

// Formata o resultado
return trimmedFraction ? `${wholeStr}.${trimmedFraction} USDC` : `${wholeStr}.0000 USDC`
} catch {
/**
* @security TRATAMENTO DE ERRO SEGURO
* Retorna a string original em caso de erro, evitando falhas catastróficas
* @critical IMPORTANTE: Em produção, seria melhor lançar um erro controlado
* ou fornecer um fallback mais específico
*/
return priceStr
}
}

/**

@function addDecimalsToPrice
@description Converte um preço legível para unidades menores (ex: 0.1 ->
100000 para USDC)
@param {string} priceStr - Preço em formato legível (ex: "0.1")
@returns {string} Preço em unidades menores (ex: "100000")
@security PADRÃO DE CASAS DECIMAIS PARA USDC
USDC tem 6 casas decimais, então multiplicamos por 10^6
@critical IMPORTANTE: Esta função é crítica para segurança financeira
Erros aqui podem resultar em perda de fundos:
- Multiplicação incorreta pode levar a valores muito altos/baixos
- Uso de ponto flutuante pode causar arredondamentos imprecisos
/
export function addDecimalsToPrice(priceStr: string) {
try {
/*
* @security CONVERSÃO SEGURO DE PREÇO
* Usa parseFloat para converter a string para número
* @critical IMPORTANTE: Em sistemas críticos, seria melhor validar
* a entrada antes da conversão para evitar injeção
*/
const price = parseFloat(priceStr)

/**
* @security CONVERSÃO PARA UNIDADES MENORES
* Multiplica por 10^6 para converter para unidades menores (USDC)
* @critical IMPORTANTE: O valor 10^6 deve corresponder à configuração
* do token no contrato inteligente (decimals())
*/
const inSmallestUnits = price * 10 ** 6

/**
* @security ARREDONDAMENTO SEGURO
* Usa Math.floor para garantir que não haja valores fracionários
* @critical IMPORTANTE: O arredondamento deve ser consistente com
* o comportamento do contrato inteligente
*/
return Math.floor(inSmallestUnits).toString()
} catch {
/**
* @security TRATAMENTO DE ERRO SEGURO
* Retorna a string original em caso de erro
* @critical IMPORTANTE: Em produção, seria melhor lançar um erro controlado
* ou fornecer um fallback mais específico
*/
return priceStr
}
}