// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {CakeNft} from "../src/CakeNft.sol";

/**
 * @title Script de Implantação do CakeNft
 * @notice Responsável por implantar o contrato CakeNft em redes de teste (Anvil/Fork)
 * @dev Utiliza Foundry Script para simular transações locais
 */
contract DeployCakeNft is Script {
    /**
     * @notice Implanta o contrato CakeNft
     * @dev Usa vm.startBroadcast() para simular o envio de transações no Foundry
     * @return cake Endereço do contrato CakeNft implantado
     */
    function deployCake() public returns (CakeNft) {
        vm.startBroadcast(); // Inicia a simulação de transação (Foundry)
        CakeNft cake = new CakeNft(); // Implanta o contrato
        vm.stopBroadcast(); // Finaliza a simulação
        return cake;
    }

    /**
     * @notice Executa o script de implantação
     * @dev Chamado automaticamente pelo Foundry ao rodar o script
     * @return Endereço do contrato CakeNft implantado
     */
    function run() external returns (address) {
        CakeNft cake = deployCake();
        return address(cake);
    }
}