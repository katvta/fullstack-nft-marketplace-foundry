// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {DeployCakeNft} from "./DeployCakeNft.s.sol";
import {DeployMarketplace} from "./DeployMarketplace.s.sol";
import {DeployMoodNft} from "./DeployMoodNft.s.sol";
import {MintAndListCake} from "./MintAndListCake.s.sol";
import {MockUSDC} from "../src/MockUSDC.sol";
import {MoodNft} from "../src/MoodNft.sol";

/**
 * @title Script de Configuração do Ambiente Anvil
 * @notice Configura rede local completa para testes
 * @dev Implantar todos os contratos + dados de teste
 */
contract SetupAnvil is Script {
    // Instâncias dos scripts de implantação
    DeployMarketplace deployMarketplace;
    DeployCakeNft deployCakeNft;
    DeployMoodNft deployMoodNft;
    MintAndListCake mintAndListCake;

    /**
     * @notice Configura ambiente de teste completo
     * @dev Fluxo:
     *      1. Implanta MockUSDC
     *      2. Implanta Marketplace
     *      3. Implanta CakeNft
     *      4. Implanta MoodNft
     *      5. Lista 4 CakeNFTs no marketplace
     *      6. Cunha MoodNFTs para contas específicas
     *      7. Distribui USDC simulado
     */
    function run() external {
        // Implantar contratos principais
        deployMarketplace = new DeployMarketplace();
        deployCakeNft = new DeployCakeNft();
        deployMoodNft = new DeployMoodNft();
        mintAndListCake = new MintAndListCake();

        // Implantar MockUSDC
        vm.startBroadcast();
        MockUSDC usdc = new MockUSDC();
        vm.stopBroadcast();
        console.log("MockUSDC implantado em:", address(usdc));

        // Configurar marketplace com USDC
        address marketplaceAddy = address(deployMarketplace.deployMarketplace(address(usdc)));
        console.log("Marketplace implantado em:", marketplaceAddy);

        // Implantar CakeNft
        address cakeAddy = deployCakeNft.run();
        console.log("CakeNft implantado em:", cakeAddy);

        // Implantar MoodNft
        address moodAddy = deployMoodNft.run();
        console.log("MoodNft implantado em:", moodAddy);

        // Listar 4 CakeNFTs no marketplace
        mintAndListCake.mintAndListCake(cakeAddy, marketplaceAddy);
        mintAndListCake.mintAndListCake(cakeAddy, marketplaceAddy);
        mintAndListCake.mintAndListCake(cakeAddy, marketplaceAddy);
        mintAndListCake.mintAndListCake(cakeAddy, marketplaceAddy);

        // Gerar bloco extra (para evitar bugs no indexer)
        mintAndListCake.justMintCake(cakeAddy);

        // Contas padrão do Anvil
        address constant ANVIL_ONE = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
        address constant ANVIL_TEN = 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720;

        // Configurar MoodNFTs e USDC para testes
        vm.startBroadcast();
        MoodNft(moodAddy).mintNftTo(ANVIL_ONE); // Cunha NFT feliz para conta 1
        MoodNft(moodAddy).mintNftTo(ANVIL_TEN);  // Cunha NFT triste para conta 10
        usdc.mint(ANVIL_ONE, 100e6);             // 100 USDC para conta 1
        usdc.mint(ANVIL_TEN, 100e6);             // 100 USDC para conta 10
        usdc.mint(ANVIL_ONE, 100e6);             // Outros 100 USDC para conta 1
        vm.stopBroadcast();
    }
}