// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {NftMarketplace} from "../src/NftMarketplace.sol";

/**
 * @title Script de Implantação do NftMarketplace
 * @notice Implanta o marketplace para negociação de NFTs
 * @dev Aceita um token de pagamento (ERC20) como parâmetro
 */
contract DeployMarketplace is Script {
    /**
     * @notice Implanta o marketplace com token de pagamento definido
     * @param paymentToken Endereço do token ERC20 usado para transações
     * @return marketplace Endereço do contrato NftMarketplace implantado
     */
    function deployMarketplace(address paymentToken) public returns (NftMarketplace) {
        vm.startBroadcast();
        NftMarketplace marketplace = new NftMarketplace(paymentToken);
        vm.stopBroadcast();
        return marketplace;
    }

    /**
     * @notice Função de execução comentada
     * @dev Mantida como exemplo, mas desabilitada para flexibilidade
     *      (Permite chamar deployMarketplace() diretamente de outros scripts)
     */
    // function run() external returns (address) {
    //     NftMarketplace marketplace = deployMarketplace();
    //     return address(marketplace);
    // }
}