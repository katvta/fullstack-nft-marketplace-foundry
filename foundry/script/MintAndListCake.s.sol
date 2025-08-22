// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {CakeNft} from "../src/CakeNft.sol";
import {NftMarketplace} from "../src/NftMarketplace.sol";

/**
 * @title Script de Cunhagem e Listagem de CakeNFT
 * @notice Cunha um CakeNFT e lista no marketplace
 * @dev Requer endereços válidos do CakeNft e Marketplace
 */
contract MintAndListCake is Script {
    // Endereços configuráveis (devem ser definidos externamente)
    address s_cakeAddress;
    address s_marketplaceAddress;

    /**
     * @notice Cunha e lista um CakeNFT
     * @dev Fluxo completo: cunhar -> aprovar marketplace -> listar item
     * @param cakeAddress Endereço do CakeNft
     * @param marketplaceAddress Endereço do NftMarketplace
     */
    function mintAndListCake(address cakeAddress, address marketplaceAddress) public {
        CakeNft cake = CakeNft(cakeAddress);
        NftMarketplace marketplace = NftMarketplace(marketplaceAddress);

        vm.startBroadcast();
        uint256 tokenId = cake.bakeCake(); // Cunha um novo NFT
        console.log("Token ID cunhado:", tokenId);
        cake.approve(marketplaceAddress, tokenId); // Aprova o marketplace para movimentar o NFT
        marketplace.listItem(cakeAddress, tokenId, 10e6); // Lista por 10 USDC (6 casas decimais)
        vm.stopBroadcast();
    }

    /**
     * @notice Apenas cunha um CakeNFT (sem listagem)
     * @dev Usado para gerar blocos extras no teste
     * @param cakeAddress Endereço do CakeNft
     */
    function justMintCake(address cakeAddress) public {
        CakeNft cake = CakeNft(cakeAddress);
        vm.startBroadcast();
        cake.bakeCake();
        vm.stopBroadcast();
    }

    /**
     * @notice Executa o fluxo principal
     * @dev Chama mintAndListCake com os endereços configurados
     */
    function run() external {
        mintAndListCake(s_cakeAddress, s_marketplaceAddress);
    }
}