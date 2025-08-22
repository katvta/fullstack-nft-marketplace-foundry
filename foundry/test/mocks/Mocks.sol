// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @title MockERC721
 * @dev Implementação simples de ERC721 para testes
 * @notice Contrato mock usado para simular NFTs em ambientes de teste
 * @custom:security NOTA: Não deve ser usado em produção, apenas para testes
 */
contract MockERC721 is ERC721 {
    /**
     * @notice Construtor do contrato mock
     * @param name Nome do token ERC721
     * @param symbol Símbolo do token ERC721
     */
    constructor(string memory name, string memory symbol) ERC721(name, symbol) {}

    /**
     * @notice Função de mint para testes
     * @dev Permite cunhar tokens diretamente (não existe em contratos reais)
     * @param to Endereço que receberá o token
     * @param tokenId ID do token a ser cunhado
     */
    function mint(address to, uint256 tokenId) external {
        _mint(to, tokenId);
    }
}

/**
 * @title MockERC20
 * @dev Implementação simples de ERC20 para testes
 * @notice Contrato mock usado para simular tokens ERC20 em ambientes de teste
 * @custom:security NOTA: Não deve ser usado em produção, apenas para testes
 */
contract MockERC20 is ERC20 {
    /**
     * @notice Construtor do contrato mock
     * @param name Nome do token ERC20
     * @param symbol Símbolo do token ERC20
     */
    constructor(string memory name, string memory symbol) ERC20(name, symbol) {}

    /**
     * @notice Função de mint para testes
     * @dev Permite cunhar tokens diretamente (não existe em contratos reais)
     * @param to Endereço que receberá os tokens
     * @param amount Quantidade de tokens a serem cunhados
     */
    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

/**
 * @title MockFailingERC20
 * @dev Implementação de ERC20 que falha nas transferências para testar cenários de erro
 * @notice Simula tokens problemáticos para verificar resiliência do sistema
 * @custom:security NOTA: Usado especificamente para testar o padrão Pull over Push
 */
contract MockFailingERC20 is ERC20 {
    /**
     * @notice Construtor do contrato mock
     * @param name Nome do token ERC20
     * @param symbol Símbolo do token ERC20
     */
    constructor(string memory name, string memory symbol) ERC20(name, symbol) {}

    /**
     * @notice Função de mint para testes
     * @dev Permite cunhar tokens diretamente
     * @param to Endereço que receberá os tokens
     * @param amount Quantidade de tokens a serem cunhados
     */
    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }

    /**
     * @notice Sobrescreve a função transfer para sempre falhar
     * @dev Usado para testar cenários onde transferências de tokens falham
     * @return Sempre retorna false
     * @custom:security NOTA: Simula tokens incompatíveis com o padrão Pull over Push
     */
    function transfer(address, /*to*/ uint256 /*amount*/ ) public pure override returns (bool) {
        return false; // Sempre falha
    }

    /**
     * @notice Sobrescreve a função transferFrom para sempre falhar
     * @dev Usado para testar cenários onde transferências de tokens falham
     * @return Sempre retorna false
     * @custom:security NOTA: Simula tokens incompatíveis com o padrão Pull over Push
     */
    function transferFrom(address, /*from*/ address, /*to*/ uint256 /*amount*/ ) public pure override returns (bool) {
        return false; // Sempre falha
    }
}

/**
 * @title MockNonReceiver
 * @dev Contrato que não pode receber tokens ERC721 corretamente
 * @notice Simula um contrato que não implementa IERC721Receiver
 * @custom:security NOTA: Usado para testar cenários onde NFTs não podem ser recebidos
 */
contract MockNonReceiver {
    // Este contrato intencionalmente não implementa IERC721Receiver

    /**
     * @notice Função de fallback para receber ETH
     * @dev Permite que o contrato receba ether, mas não tokens ERC721
     */
    receive() external payable {}
}