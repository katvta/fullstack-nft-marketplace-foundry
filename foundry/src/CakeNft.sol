// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";

/**
 * @title CakeNFT
 * @notice Contrato que permite aos usuários "assarem" bolos NFTs com cores aleatórias
 * @dev Gera SVGs de bolos únicos baseados em uma semente pseudo-aleatória
 * @custom:security NOTA DE SEGURANÇA: Utiliza aleatoriedade insegura (block.timestamp e block.number)
 */
contract CakeNft is ERC721, Ownable {
    // Erro personalizado para quando tenta-se obter o tokenURI de um token inexistente
    error ERC721Metadata__URI_QueryFor_NonExistentToken();

    /*//////////////////////////////////////////////////////////////
                                 TIPOS
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Estrutura que define as cores de diferentes partes do bolo
     * @dev Contém cores para: placa, camada inferior, camada superior, cobertura, vela, decorações e swirls de glacê
     */
    struct CakeColors {
        string plateColor;
        string bottomColor;
        string topColor;
        string frostingColor;
        string candleColor;
        string decorationsColor;
        string icingSwirlsColor;
    }

    /*//////////////////////////////////////////////////////////////
                            VARIÁVEIS DE ESTADO
    //////////////////////////////////////////////////////////////*/
    // Texto fixo usado para definir a cor da borda nos elementos SVG
    string constant STROKE_TEXT = '" stroke="';
    
    // Parte inicial do SVG do bolo
    string constant CAKE_STARTER =
        '<svg viewBox="0 0 300 300" xmlns="http://www.w3.org/2000/svg"> <ellipse cx="150" cy="230" rx="120" ry="15" fill="';

    // Cada seção do bolo está dividida em partes para inserir cores dinamicamente
    // Placa do bolo
    string constant CAKE_PLATE_NO_COLOR_PART_TWO = '" stroke-width="1.5"/>';

    // Camada inferior do bolo
    string constant BOTTOM_CAKE_LAYER_NO_COLOR_PART_ONE =
        '<rect x="60" y="170" width="180" height="60" rx="10" ry="10" fill="';
    string constant BOTTOM_CAKE_LAYER_NO_COLOR_PART_TWO = '" stroke-width="1"/>';

    // Camada superior do bolo
    string constant TOP_CAKE_LAYER_NO_COLOR_PART_ONE =
        '<rect x="85" y="120" width="130" height="50" rx="10" ry="10" fill="';
    string constant TOP_CAKE_LAYER_NO_COLOR_PART_TWO = '" stroke-width="1"/>';

    // Cobertura superior
    string constant FROSTING_TOP_NO_COLOR_PART_ONE = '<ellipse cx="150" cy="120" rx="65" ry="10" fill="';
    string constant FROSTING_TOP_NO_COLOR_PART_TWO = '" stroke-width="0.5"/>';

    // Vela
    string constant CANDLE_NO_COLOR_PART_ONE = '<rect x="146" y="85" width="8" height="35" fill="';
    string constant CANDLE_NO_COLOR_PART_TWO = '" stroke-width="0.5"/>';

    // Chama da vela (cor fixa)
    string constant CANDLE_FLAME =
        '<path d="M150,85 Q150,75 150,85 M146,85 Q150,75 154,85" fill="#ffdd55" stroke="#ffcc00" stroke-width="1"/>';

    // Decorações (círculos)
    string constant DECORATION_CIRCLE_NO_COLOR_PART_ONE = '<circle cx="115" cy="145" r="5" fill="';
    string constant DECORATION_CIRCLE_NO_COLOR_PART_TWO = '"/><circle cx="150" cy="145" r="5" fill="';
    string constant DECORATION_CIRCLE_NO_COLOR_PART_THREE = '"/><circle cx="185" cy="145" r="5" fill="';
    string constant DECORATION_CIRCLE_NO_COLOR_PART_FOUR = '"/>';

    // Glacê decorativo
    string constant ICING_SWIRLS_NO_COLOR_PART_ONE =
        '<path d="M70,170 C90,160 110,180 130,170 C150,160 170,180 190,170 C210,160 230,180 250,170" fill="none" stroke="';
    string constant ICING_SWIRLS_NO_COLOR_PART_TWO = '" stroke-width="3" stroke-linecap="round"/>';
    
    // Fechamento da tag SVG
    string constant END_SVG = "</svg>";

    // Contador de tokens - usado para gerar novos IDs de token sequenciais
    uint256 private s_tokenCounter;
    
    // Mapeamento que armazena o URI da imagem SVG para cada token
    mapping(uint256 tokenId => string imageUri) private s_tokenIdToImageUri;

    // Evento emitido quando um novo NFT é criado
    event CreatedNFT(uint256 indexed tokenId);

    /*//////////////////////////////////////////////////////////////
                               FUNÇÕES
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Construtor do contrato
     * @dev Define o nome e símbolo do NFT e estabelece o proprietário inicial
     */
    constructor() ERC721("Cake NFT", "CN") Ownable(msg.sender) {}

    /**
     * @notice Permite que um usuário "asse" um bolo (cunhe um NFT)
     * @dev Gera um bolo com cores pseudo-aleatórias baseadas em uma semente
     * @return tokenId O ID do token recém-criado
     * @custom:security NOTA DE SEGURANÇA: Utiliza aleatoriedade insegura (block.timestamp e block.number)
     *          Qualquer um pode prever as cores do bolo antes da transação ser minerada
     */
    function bakeCake() public returns (uint256) {
        uint256 tokenCounter = s_tokenCounter;

        // GERADOR DE SEED INSEGURO!!
        // NOTA: Usar block.timestamp e block.number para aleatoriedade é inseguro
        //       Pois mineradores podem manipular esses valores
        uint256 cakeSeed = uint256(keccak256(abi.encodePacked(msg.sender, tokenCounter, block.number, block.timestamp)));
        
        // Gera o SVG do bolo com base na seed
        string memory cakeSvg = createSvgCakeFromSeed(cakeSeed);
        // Converte o SVG para URI base64
        string memory imageUri = svgToImageURI(cakeSvg);

        // Cunha o NFT para o remetente da transação
        _safeMint(msg.sender, tokenCounter);

        // Armazena o URI da imagem para este token
        s_tokenIdToImageUri[tokenCounter] = imageUri;
        emit CreatedNFT(tokenCounter);
        s_tokenCounter = s_tokenCounter + 1;
        return tokenCounter;
    }

    /**
     * @notice Sobrescreve a função baseURI do ERC721
     * @dev Define o prefixo para o tokenURI (dados JSON codificados em base64)
     * @return string O base URI para o tokenURI
     */
    function _baseURI() internal pure override returns (string memory) {
        return "data:application/json;base64,";
    }

    /**
     * @notice Converte um SVG para uma URI base64
     * @dev Formato: "data:image/svg+xml;base64,[dados_codificados]"
     * @param svg O conteúdo SVG a ser convertido
     * @return string A URI codificada em base64
     */
    function svgToImageURI(string memory svg) public pure returns (string memory) {
        string memory baseURI = "data:image/svg+xml;base64,";
        // Codifica o SVG em base64
        string memory svgBase64Encoded = Base64.encode(bytes(string(abi.encodePacked(svg))));
        // Monta a URI completa
        return string(abi.encodePacked(baseURI, svgBase64Encoded));
    }

    /**
     * @notice Sobrescreve a função tokenURI do ERC721
     * @dev Gera o metadata JSON para o token, incluindo o URI da imagem
     * @param tokenId O ID do token para o qual obter o URI
     * @return string O token URI completo
     */
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        if (ownerOf(tokenId) == address(0)) {
            revert ERC721Metadata__URI_QueryFor_NonExistentToken();
        }

        string memory imageURI = s_tokenIdToImageUri[tokenId];

        return string(
            abi.encodePacked(
                _baseURI(),
                Base64.encode(
                    bytes(
                        abi.encodePacked(
                            '{"name":"',
                            name(), // Nome do NFT (pode ser personalizado)
                            '", "description":"A delicious pseudo-random cake!", ',
                            '"attributes": [{"trait_type": "yummy", "value": 100}], "image":"',
                            imageURI,
                            '"}'
                        )
                    )
                )
            )
        );
    }

    /**
     * @notice Gera uma cor hexadecimal aleatória a partir de uma seed
     * @dev Usa os últimos 6 dígitos da seed para criar uma cor (#xxxxxx)
     * @param seed O valor numérico usado para gerar a cor
     * @return string A cor no formato hexadecimal (#xxxxxx)
     */
    function generateColorFromSeed(uint256 seed) public pure returns (string memory) {
        bytes16 characters = "0123456789abcdef";
        bytes memory buffer = new bytes(7);

        buffer[0] = "#";

        for (uint256 i = 0; i < 6; i++) {
            uint8 hexDigit = uint8((seed >> (i * 8)) & 0xFF) % 16;
            buffer[i + 1] = bytes1(characters[hexDigit]);
        }

        return string(buffer);
    }

    /**
     * @notice Gera o SVG completo de um bolo com base em uma seed
     * @dev Cria um bolo com 7 partes coloridas, cada uma com uma cor gerada da seed
     * @param cakeSeed A seed usada para determinar as cores do bolo
     * @return string O SVG completo do bolo
     */
    function createSvgCakeFromSeed(uint256 cakeSeed) public pure returns (string memory) {
        string memory finalCake = CAKE_STARTER;
        CakeColors memory cakeColors;

        // Gera cores únicas para cada parte do bolo
        cakeColors.plateColor = generateColorFromSeed(cakeSeed);
        cakeColors.bottomColor = generateColorFromSeed(uint256(keccak256(abi.encodePacked(cakeSeed, uint256(1)))));
        cakeColors.topColor = generateColorFromSeed(uint256(keccak256(abi.encodePacked(cakeSeed, uint256(2)))));
        cakeColors.frostingColor = generateColorFromSeed(uint256(keccak256(abi.encodePacked(cakeSeed, uint256(3)))));
        cakeColors.candleColor = generateColorFromSeed(uint256(keccak256(abi.encodePacked(cakeSeed, uint256(4)))));
        cakeColors.decorationsColor = generateColorFromSeed(uint256(keccak256(abi.encodePacked(cakeSeed, uint256(5)))));
        cakeColors.icingSwirlsColor = generateColorFromSeed(uint256(keccak256(abi.encodePacked(cakeSeed, uint256(6)))));

        // Monta o SVG completo concatenando todas as partes com suas respectivas cores
        finalCake = string.concat(
            finalCake,
            cakeColors.plateColor,
            STROKE_TEXT,
            cakeColors.plateColor,
            CAKE_PLATE_NO_COLOR_PART_TWO,
            // Camada inferior
            BOTTOM_CAKE_LAYER_NO_COLOR_PART_ONE,
            cakeColors.bottomColor,
            STROKE_TEXT,
            cakeColors.bottomColor,
            BOTTOM_CAKE_LAYER_NO_COLOR_PART_TWO,
            // Camada superior
            TOP_CAKE_LAYER_NO_COLOR_PART_ONE,
            cakeColors.topColor,
            STROKE_TEXT,
            cakeColors.topColor,
            TOP_CAKE_LAYER_NO_COLOR_PART_TWO,
            // Cobertura superior
            FROSTING_TOP_NO_COLOR_PART_ONE,
            cakeColors.frostingColor,
            STROKE_TEXT,
            cakeColors.frostingColor,
            FROSTING_TOP_NO_COLOR_PART_TWO,
            // Vela
            CANDLE_NO_COLOR_PART_ONE,
            cakeColors.candleColor,
            STROKE_TEXT,
            cakeColors.candleColor,
            CANDLE_NO_COLOR_PART_TWO,
            // Chama
            CANDLE_FLAME,
            // Decorações
            DECORATION_CIRCLE_NO_COLOR_PART_ONE,
            cakeColors.decorationsColor,
            DECORATION_CIRCLE_NO_COLOR_PART_TWO,
            cakeColors.decorationsColor,
            DECORATION_CIRCLE_NO_COLOR_PART_THREE,
            cakeColors.decorationsColor,
            DECORATION_CIRCLE_NO_COLOR_PART_FOUR,
            // Glacê
            ICING_SWIRLS_NO_COLOR_PART_ONE,
            cakeColors.icingSwirlsColor,
            ICING_SWIRLS_NO_COLOR_PART_TWO,
            END_SVG
        );
        return finalCake;
    }

    /*//////////////////////////////////////////////////////////////
                                GETTERS
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Retorna o contador atual de tokens
     * @dev Usado para saber quantos bolos já foram "assados"
     * @return uint256 O número atual de tokens emitidos
     */
    function getTokenCounter() public view returns (uint256) {
        return s_tokenCounter;
    }
}