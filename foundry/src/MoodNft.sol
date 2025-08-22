// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";

/**
 * @title MoodNft
 * @notice NFT que reflete o "humor" do proprietário (feliz ou triste)
 * @dev Permite ao proprietário mudar o estado do NFT entre feliz e triste
 */
contract MoodNft is ERC721, Ownable {
    // Erro personalizado para quando tenta-se obter o tokenURI de um token inexistente
    error ERC721Metadata__URI_QueryFor_NonExistentToken();
    // Erro personalizado para quando alguém tenta mudar o estado de um NFT que não é seu
    error MoodNft__CantFlipMoodIfNotOwner();

    /**
     * @notice Enumeração que define os dois estados possíveis do NFT
     * @dev HAPPY = estado feliz, SAD = estado triste
     */
    enum NFTState {
        HAPPY,
        SAD
    }

    // Contador de tokens
    uint256 private s_tokenCounter;
    // URI da imagem SVG para o estado triste
    string private s_sadSvgUri;
    // URI da imagem SVG para o estado feliz
    string private s_happySvgUri;

    // Mapeamento que armazena o estado atual de cada token
    mapping(uint256 => NFTState) private s_tokenIdToState;

    // Evento emitido quando um novo NFT é criado
    event CreatedNFT(uint256 indexed tokenId);

    /**
     * @notice Construtor do contrato
     * @dev Define o nome e símbolo do NFT e armazena os URIs dos SVGs
     * @param sadSvgUri URI do SVG para o estado triste
     * @param happySvgUri URI do SVG para o estado feliz
     */
    constructor(string memory sadSvgUri, string memory happySvgUri) ERC721("Mood NFT", "MN") Ownable(msg.sender) {
        s_tokenCounter = 0;
        s_sadSvgUri = sadSvgUri;
        s_happySvgUri = happySvgUri;
    }

    /**
     * @notice Cunha um novo Mood NFT para o remetente da transação
     */
    function mintNft() public {
        uint256 tokenCounter = s_tokenCounter;
        _safeMint(msg.sender, tokenCounter);
        s_tokenCounter = s_tokenCounter + 1;
        emit CreatedNFT(tokenCounter);
    }

    /**
     * @notice Cunha um novo Mood NFT para um endereço específico
     * @dev Usado principalmente em scripts de teste
     * @param to Endereço que receberá o NFT
     */
    function mintNftTo(address to) public {
        uint256 tokenCounter = s_tokenCounter;
        _safeMint(to, tokenCounter);
        s_tokenCounter = s_tokenCounter + 1;
        emit CreatedNFT(tokenCounter);
    }

    /**
     * @notice Alterna o estado do NFT entre feliz e triste
     * @dev Apenas o proprietário ou alguém com aprovação pode chamar esta função
     * @param tokenId O ID do token cujo estado deve ser alterado
     */
    function flipMood(uint256 tokenId) public {
        // Verifica se o chamador é o proprietário ou está aprovado para este token
        if (getApproved(tokenId) != msg.sender && ownerOf(tokenId) != msg.sender) {
            revert MoodNft__CantFlipMoodIfNotOwner();
        }

        // Alterna entre os estados
        if (s_tokenIdToState[tokenId] == NFTState.HAPPY) {
            s_tokenIdToState[tokenId] = NFTState.SAD;
        } else {
            s_tokenIdToState[tokenId] = NFTState.HAPPY;
        }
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
     * @notice Sobrescreve a função tokenURI do ERC721
     * @dev Retorna metadados diferentes dependendo do estado atual do NFT
     * @param tokenId O ID do token para o qual obter o URI
     * @return string O token URI completo
     */
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        if (ownerOf(tokenId) == address(0)) {
            revert ERC721Metadata__URI_QueryFor_NonExistentToken();
        }
        string memory imageURI = s_happySvgUri;

        // Seleciona o URI da imagem com base no estado atual
        if (s_tokenIdToState[tokenId] == NFTState.SAD) {
            imageURI = s_sadSvgUri;
        }
        return string(
            abi.encodePacked(
                _baseURI(),
                Base64.encode(
                    bytes(
                        abi.encodePacked(
                            '{"name":"',
                            name(), // Nome do NFT
                            '", "description":"An NFT that reflects the mood of the owner, 100% on Chain!", ',
                            '"attributes": [{"trait_type": "moodiness", "value": 100}], "image":"',
                            imageURI,
                            '"}'
                        )
                    )
                )
            )
        );
    }

    /**
     * @notice Retorna o URI do SVG feliz
     * @dev Usado para testes e verificação
     * @return string O URI do SVG feliz
     */
    function getHappySVG() public view returns (string memory) {
        return s_happySvgUri;
    }

    /**
     * @notice Retorna o URI do SVG triste
     * @dev Usado para testes e verificação
     * @return string O URI do SVG triste
     */
    function getSadSVG() public view returns (string memory) {
        return s_sadSvgUri;
    }

    /**
     * @notice Retorna o contador atual de tokens
     * @dev Usado para saber quantos Mood NFTs já foram criados
     * @return uint256 O número atual de tokens emitidos
     */
    function getTokenCounter() public view returns (uint256) {
        return s_tokenCounter;
    }
}