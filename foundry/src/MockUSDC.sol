// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @title MockUSDC
 * @notice Token ERC20 mock para simular o USDC em ambientes de teste
 * @dev Implementa as funcionalidades básicas do USDC para testes locais
 */
contract MockUSDC is ERC20 {
    /**
     * @notice Construtor do contrato
     * @dev Define o nome e símbolo do token
     */
    constructor() ERC20("USDC", "USDC") {}

    /**
     * @notice Função de mint para testes
     * @dev Permite criar novos tokens para qualquer conta (apenas para testes)
     * @param to Endereço que receberá os tokens
     * @param amount Quantidade de tokens a serem cunhados
     * @return bool Sempre retorna true
     */
    function mint(address to, uint256 amount) public returns (bool) {
        _mint(to, amount);
        return true;
    }

    /**
     * @notice Sobrescreve a função decimals do ERC20
     * @dev O USDC real tem 6 casas decimais (ao contrário do padrão de 18)
     * @return uint8 Retorna 6, indicando as casas decimais do token
     */
    function decimals() public pure override returns (uint8) {
        return 6;
    }
}