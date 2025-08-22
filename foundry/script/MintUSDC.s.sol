// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {MockUSDC} from "../src/MockUSDC.sol";

/**
 * @title Script de Mint de MockUSDC
 * @notice Cunha tokens USDC simulados para testes
 * @dev Configurado para rede Anvil (endereços padrão)
 */
contract MintUSDC is Script {
    // Endereços padrão do Anvil
    address constant ANVIL_USDC = 0x5FbDB2315678afecb367f032d93F642f64180aa3;
    address constant ANVIL_ONE = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;

    /**
     * @notice Cunha 100 USDC para a conta ANVIL_ONE
     * @dev Quantidade em unidades menores (10e6 = 10 tokens com 6 decimais)
     */
    function run() public {
        MockUSDC usdc = MockUSDC(ANVIL_USDC);
        vm.startBroadcast();
        usdc.mint(ANVIL_ONE, 100e6); // 100 tokens (10^6 unidades menores)
        vm.stopBroadcast();
    }
}