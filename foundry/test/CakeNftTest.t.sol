// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {CakeNft} from "../src/CakeNft.sol";
import {Test, console2} from "forge-std/Test.sol";

/**
 * @title Teste Básico do CakeNft
 * @dev Testes unitários para verificar a funcionalidade básica do CakeNft
 * @notice Foca na geração de SVGs e na cunhagem de NFTs
 */
contract BasicNftTest is Test {
    // Instância do contrato CakeNft para testes
    CakeNft public cakeNft;
    // Endereço de usuário de teste
    address public user;

    /**
     * @notice Configura o ambiente de teste antes de cada teste
     * @dev Implanta o contrato CakeNft e cria um endereço de usuário de teste
     */
    function setUp() public {
        cakeNft = new CakeNft();
        user = makeAddr("user");
    }

    /**
     * @notice Testa a função bakeCake()
     * @dev Verifica se um NFT é corretamente cunhado e se o tokenURI é gerado
     * @custom:security NOTA: Este teste não verifica a aleatoriedade insegura do contrato
     */
    function testBakeCake() public {
        // Simula a transação vinda do usuário
        vm.prank(user);
        // Chama a função bakeCake para cunhar um NFT
        cakeNft.bakeCake();

        // Exibe o tokenURI do primeiro NFT (ID 0)
        console2.log(cakeNft.tokenURI(0));

        // Gera um SVG específico usando uma seed fixa (55) para teste
        string memory svg = cakeNft.createSvgCakeFromSeed(55);
        // Exibe o SVG gerado
        console2.log(svg);
    }
}