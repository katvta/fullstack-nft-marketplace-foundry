// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/**
 * @title NftMarketplace
 * @notice Marketplace descentralizado para NFTs com pagamento em ERC20
 * @dev Implementa funcionalidades básicas de listagem, compra e cancelamento
 * @custom:security NOTA DE SEGURANÇA: Utiliza padrão Pull over Push para evitar problemas com transferências
 */
contract NftMarketplace is ReentrancyGuard {
    using SafeERC20 for IERC20;

    // Erros personalizados para diferentes cenários de falha
    error ItemNotForSale(address nftAddress, uint256 tokenId);
    error NotListed(address nftAddress, uint256 tokenId);
    error AlreadyListed(address nftAddress, uint256 tokenId);
    error NoProceeds();
    error NotOwner();
    error NotApprovedForMarketplace();
    error PriceMustBeAboveZero();

    /*//////////////////////////////////////////////////////////////
                                 TIPOS
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Estrutura que define uma listagem no marketplace
     * @dev Contém o preço e o vendedor do NFT
     */
    struct Listing {
        uint256 price;
        address seller;
    }

    // Eventos para registrar atividades no marketplace
    event ItemListed(address indexed seller, address indexed nftAddress, uint256 indexed tokenId, uint256 price);
    event ItemCanceled(address indexed seller, address indexed nftAddress, uint256 indexed tokenId);
    event ItemBought(address indexed buyer, address indexed nftAddress, uint256 indexed tokenId, uint256 price);

    /*//////////////////////////////////////////////////////////////
                            VARIÁVEIS DE ESTADO
    //////////////////////////////////////////////////////////////*/
    // Token de pagamento aceito pelo marketplace (ex: USDC)
    IERC20 private s_paymentToken;
    
    // Mapeamento que armazena as listagens: [nftAddress][tokenId] -> Listing
    mapping(address => mapping(uint256 => Listing)) private s_listings;
    
    // Mapeamento que armazena os ganhos de cada vendedor
    mapping(address => uint256) private s_proceeds;

    /*//////////////////////////////////////////////////////////////
                               MODIFICADORES
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Modificador que verifica se um NFT não está listado
     * @dev Reverte se o NFT já estiver listado
     */
    modifier notListed(address nftAddress, uint256 tokenId) {
        Listing memory listing = s_listings[nftAddress][tokenId];
        if (listing.price > 0) {
            revert AlreadyListed(nftAddress, tokenId);
        }
        _;
    }

    /**
     * @notice Modificador que verifica se um NFT está listado
     * @dev Reverte se o NFT não estiver listado
     */
    modifier isListed(address nftAddress, uint256 tokenId) {
        Listing memory listing = s_listings[nftAddress][tokenId];
        if (listing.price <= 0) {
            revert NotListed(nftAddress, tokenId);
        }
        _;
    }

    /**
     * @notice Modificador que verifica se o chamador é o proprietário do NFT
     * @dev Reverte se o chamador não for o proprietário
     */
    modifier isOwner(address nftAddress, uint256 tokenId, address spender) {
        IERC721 nft = IERC721(nftAddress);
        address owner = nft.ownerOf(tokenId);
        if (spender != owner) {
            revert NotOwner();
        }
        _;
    }

    /*//////////////////////////////////////////////////////////////
                             FUNÇÕES PRINCIPAIS
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Construtor do contrato
     * @dev Define o token de pagamento aceito pelo marketplace
     * @param paymentToken Endereço do token ERC20 usado para transações
     * @custom:security NOTA DE SEGURANÇA: Alguns tokens não são compatíveis com este contrato!
     *          Tokens com taxas ou lógica especial podem causar problemas
     */
    constructor(address paymentToken) {
        // ATENÇÃO: Muitos tokens não são compatíveis com este contrato!
        s_paymentToken = IERC20(paymentToken);
    }

    /**
     * @notice Lista um NFT para venda no marketplace
     * @param nftAddress Endereço do contrato do NFT
     * @param tokenId ID do token a ser listado
     * @param price Preço de venda (em unidades menores do token de pagamento)
     */
    function listItem(address nftAddress, uint256 tokenId, uint256 price)
        external
        notListed(nftAddress, tokenId)
        isOwner(nftAddress, tokenId, msg.sender)
    {
        if (price <= 0) {
            revert PriceMustBeAboveZero();
        }
        IERC721 nft = IERC721(nftAddress);
        if (nft.getApproved(tokenId) != address(this)) {
            revert NotApprovedForMarketplace();
        }
        emit ItemListed(msg.sender, nftAddress, tokenId, price);
        s_listings[nftAddress][tokenId] = Listing(price, msg.sender);
    }

    /**
     * @notice Cancela uma listagem existente
     * @param nftAddress Endereço do contrato do NFT
     * @param tokenId ID do token a ser removido da listagem
     */
    function cancelListing(address nftAddress, uint256 tokenId)
        external
        isOwner(nftAddress, tokenId, msg.sender)
        isListed(nftAddress, tokenId)
    {
        emit ItemCanceled(msg.sender, nftAddress, tokenId);
        delete (s_listings[nftAddress][tokenId]);
    }

    /**
     * @notice Compra um NFT listado
     * @param nftAddress Endereço do contrato do NFT
     * @param tokenId ID do token a ser comprado
     * @dev NOTA: O proprietário do NFT poderia remover a aprovação do marketplace,
     *           o que faria com que esta função falhasse
     * @custom:security NOTA DE SEGURANÇA: Utiliza o padrão Pull over Push para evitar problemas com transferências
     *          Consulte https://fravoll.github.io/solidity-patterns/pull_over_push.html para mais detalhes
     */
    function buyItem(address nftAddress, uint256 tokenId) external payable isListed(nftAddress, tokenId) nonReentrant {
        Listing memory listedItem = s_listings[nftAddress][tokenId];
        // Adiciona o valor da venda aos ganhos do vendedor
        s_proceeds[listedItem.seller] += listedItem.price;
        // NOTA: Em vez de enviar o dinheiro diretamente ao vendedor, armazena os ganhos
        //       Isso segue o padrão Pull over Push para evitar falhas em transferências
        emit ItemBought(msg.sender, nftAddress, tokenId, listedItem.price);
        delete (s_listings[nftAddress][tokenId]);

        // Transfere o pagamento do comprador para o marketplace
        s_paymentToken.safeTransferFrom(msg.sender, address(this), listedItem.price);
        // Transfere o NFT do vendedor para o comprador
        IERC721(nftAddress).safeTransferFrom(listedItem.seller, msg.sender, tokenId);
    }

    /**
     * @notice Atualiza o preço de uma listagem existente
     * @param nftAddress Endereço do contrato do NFT
     * @param tokenId ID do token cujo preço deve ser atualizado
     * @param newPrice Novo preço de venda
     */
    function updateListing(address nftAddress, uint256 tokenId, uint256 newPrice)
        external
        isListed(nftAddress, tokenId)
        nonReentrant
        isOwner(nftAddress, tokenId, msg.sender)
    {
        if (newPrice <= 0) {
            revert PriceMustBeAboveZero();
        }
        s_listings[nftAddress][tokenId].price = newPrice;
        emit ItemListed(msg.sender, nftAddress, tokenId, newPrice);
    }

    /**
     * @notice Permite que vendedores retirem seus ganhos
     * @dev Implementa o padrão Pull (em vez de Push) para transferências
     * @custom:security NOTA DE SEGURANÇA: Segue o padrão Pull over Push para segurança
     *          Consulte https://fravoll.github.io/solidity-patterns/pull_over_push.html
     */
    function withdrawProceeds() external {
        uint256 proceeds = s_proceeds[msg.sender];
        if (proceeds <= 0) {
            revert NoProceeds();
        }
        s_proceeds[msg.sender] = 0;
        s_paymentToken.safeTransfer(msg.sender, proceeds);
    }

    /*//////////////////////////////////////////////////////////////
                            FUNÇÕES DE LEITURA
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Retorna os detalhes de uma listagem
     * @param nftAddress Endereço do contrato do NFT
     * @param tokenId ID do token
     * @return Listing Os detalhes da listagem
     */
    function getListing(address nftAddress, uint256 tokenId) external view returns (Listing memory) {
        return s_listings[nftAddress][tokenId];
    }

    /**
     * @notice Retorna os ganhos acumulados de um vendedor
     * @param seller Endereço do vendedor
     * @return uint256 Os ganhos acumulados
     */
    function getProceeds(address seller) external view returns (uint256) {
        return s_proceeds[seller];
    }

    /**
     * @notice Retorna o endereço do token de pagamento
     * @return address O endereço do token ERC20 aceito
     */
    function getPaymentToken() external view returns (address) {
        return address(s_paymentToken);
    }
}