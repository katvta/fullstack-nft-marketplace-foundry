// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Script} from "forge-std/Script.sol";
import {MoodNft} from "../src/MoodNft.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";
import {console} from "forge-std/console.sol";

/**
 * @title Script de Implantação do MoodNft
 * @notice Implanta NFTs com SVGs dinâmicos (feliz/triste)
 * @dev Lê arquivos SVG locais durante a execução (funciona apenas no Foundry)
 */
contract DeployMoodNft is Script {
    /**
     * @notice Executa o script de implantação
     * @dev Retorna o endereço do contrato implantado
     * @return Endereço do MoodNft
     */
    function run() external returns (address) {
        return address(deployMoodNft());
    }

    /**
     * @notice Implanta o MoodNft com SVGs pré-processados
     * @dev Lê arquivos SVG do sistema de arquivos local (./images/)
     * @return moodNft Endereço do contrato implantado
     */
    function deployMoodNft() public returns (MoodNft) {
        // Lê os SVGs de arquivos locais (funcionalidade específica do Foundry)
        string memory sadSvg = vm.readFile("./images/sad.svg");
        string memory happySvg = vm.readFile("./images/happy.svg");

        vm.startBroadcast();
        // Converte SVGs para URIs base64 e passa ao contrato
        MoodNft moodNft = new MoodNft(svgToImageURI(sadSvg), svgToImageURI(happySvg));
        vm.stopBroadcast();
        return moodNft;
    }

    /**
     * @notice Converte SVG para URI de imagem compatível com NFTs
     * @dev Formato: "data:image/svg+xml;base64,[dados_codificados]"
     * @param svg Conteúdo bruto do SVG
     * @return URI codificada em base64
     */
    function svgToImageURI(string memory svg) public pure returns (string memory) {
        string memory baseURI = "data:image/svg+xml;base64,";
        // Codifica o SVG em base64
        string memory svgBase64Encoded = Base64.encode(bytes(abi.encodePacked(svg)));
        // Monta a URI completa
        return string(abi.encodePacked(baseURI, svgBase64Encoded));
    }
}