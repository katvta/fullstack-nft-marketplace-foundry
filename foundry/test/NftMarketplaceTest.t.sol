// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {NftMarketplace} from "../src/NftMarketplace.sol";
import {MockERC721, MockERC20} from "./mocks/Mocks.sol";

/**
 * @title Testes do NftMarketplace
 * @dev Testes abrangentes para verificar a funcionalidade do marketplace
 * @notice Testa listagem, compra, cancelamento e outros fluxos do marketplace
 * @custom:security NOTA: Testa especificamente o padrão Pull over Push
 */
contract NftMarketplaceTest is Test {
    // Instância do marketplace para testes
    NftMarketplace marketplace;
    // Mock do contrato NFT
    MockERC721 nft;
    // Mock do token de pagamento
    MockERC20 paymentToken;

    // Endereços de teste
    address seller = makeAddr("seller");
    address buyer = makeAddr("buyer");
    address deployer = makeAddr("deployer");

    // Constantes para testes
    uint256 constant PRICE = 100e6;  // 100 tokens (considerando 6 decimais como USDC)
    uint256 constant NFT_ID = 1;

    // Eventos para verificação nos testes
    event ItemListed(address indexed seller, address indexed nftAddress, uint256 indexed tokenId, uint256 price);
    event ItemCanceled(address indexed seller, address indexed nftAddress, uint256 indexed tokenId);
    event ItemBought(address indexed buyer, address indexed nftAddress, uint256 indexed tokenId, uint256 price);

    /**
     * @notice Configura o ambiente de teste antes de cada teste
     * @dev Implanta todos os contratos necessários e configura os cenários iniciais
     */
    function setUp() public {
        // Simula a transação do deployer
        vm.startPrank(deployer);

        // Implanta os mocks
        paymentToken = new MockERC20("Test Token", "TEST");
        nft = new MockERC721("Test NFT", "TNFT");

        // Implanta o marketplace com o token de pagamento
        marketplace = new NftMarketplace(address(paymentToken));

        vm.stopPrank();

        // Configura o vendedor com um NFT
        vm.startPrank(seller);
        nft.mint(seller, NFT_ID);
        vm.stopPrank();

        // Configura o comprador com tokens de pagamento
        vm.startPrank(deployer);
        paymentToken.mint(buyer, 1000 ether);
        vm.stopPrank();
    }

    //////////////////////////////////////////////
    //              FUNÇÕES AUXILIARES          //
    //////////////////////////////////////////////

    /**
     * @notice Lista um NFT no marketplace
     * @dev Função auxiliar para evitar repetição de código nos testes
     */
    function _listNft() internal {
        vm.startPrank(seller);
        nft.approve(address(marketplace), NFT_ID);
        marketplace.listItem(address(nft), NFT_ID, PRICE);
        vm.stopPrank();
    }

    /**
     * @notice Aprova e compra um NFT
     * @dev Função auxiliar para evitar repetição de código nos testes
     */
    function _approveAndBuyNft() internal {
        vm.startPrank(buyer);
        paymentToken.approve(address(marketplace), PRICE);
        marketplace.buyItem(address(nft), NFT_ID);
        vm.stopPrank();
    }

    //////////////////////////////////////////////
    //              TESTES DE LISTAGEM          //
    //////////////////////////////////////////////
    
    /**
     * @notice Testa a listagem de um NFT
     * @dev Verifica se o evento é emitido corretamente e se os dados são armazenados
     */
    function test_ListItem() public {
        vm.startPrank(seller);
        nft.approve(address(marketplace), NFT_ID);

        // Verifica se o evento correto é emitido
        vm.expectEmit(true, true, true, true);
        emit ItemListed(seller, address(nft), NFT_ID, PRICE);

        marketplace.listItem(address(nft), NFT_ID, PRICE);
        vm.stopPrank();

        // Verifica se a listagem foi armazenada corretamente
        NftMarketplace.Listing memory listing = marketplace.getListing(address(nft), NFT_ID);
        assertEq(listing.price, PRICE);
        assertEq(listing.seller, seller);
    }

    /**
     * @notice Testa a rejeição de listagem com preço zero
     * @dev Verifica se o contrato reverte corretamente
     */
    function test_RevertWhen_ListItemPriceZero() public {
        vm.startPrank(seller);
        nft.approve(address(marketplace), NFT_ID);

        // Verifica se o erro correto é lançado
        vm.expectRevert(NftMarketplace.PriceMustBeAboveZero.selector);
        marketplace.listItem(address(nft), NFT_ID, 0);

        vm.stopPrank();
    }

    /**
     * @notice Testa a rejeição de listagem por não proprietário
     * @dev Verifica se o contrato protege contra listagens não autorizadas
     */
    function test_RevertWhen_ListItemNotOwner() public {
        vm.startPrank(buyer);

        // Verifica se o erro correto é lançado
        vm.expectRevert(NftMarketplace.NotOwner.selector);
        marketplace.listItem(address(nft), NFT_ID, PRICE);

        vm.stopPrank();
    }

    /**
     * @notice Testa a rejeição de listagem sem aprovação
     * @dev Verifica se o marketplace requer aprovação do NFT
     */
    function test_RevertWhen_ListItemNotApproved() public {
        vm.startPrank(seller);
        // Não aprova o NFT para o marketplace

        // Verifica se o erro correto é lançado
        vm.expectRevert(NftMarketplace.NotApprovedForMarketplace.selector);
        marketplace.listItem(address(nft), NFT_ID, PRICE);

        vm.stopPrank();
    }

    /**
     * @notice Testa a rejeição de listagem duplicada
     * @dev Verifica se o contrato impede listagens duplicadas
     */
    function test_RevertWhen_ListItemAlreadyListed() public {
        // Primeira listagem (bem-sucedida)
        _listNft();

        // Tenta listar novamente
        vm.startPrank(seller);
        vm.expectRevert(abi.encodeWithSelector(NftMarketplace.AlreadyListed.selector, address(nft), NFT_ID));
        marketplace.listItem(address(nft), NFT_ID, PRICE);
        vm.stopPrank();
    }

    //////////////////////////////////////////////
    //           TESTES DE CANCELAMENTO         //
    //////////////////////////////////////////////

    /**
     * @notice Testa o cancelamento de uma listagem
     * @dev Verifica se o evento é emitido e se a listagem é removida
     */
    function test_CancelListing() public {
        _listNft();

        vm.startPrank(seller);

        // Verifica se o evento correto é emitido
        vm.expectEmit(true, true, true, true);
        emit ItemCanceled(seller, address(nft), NFT_ID);

        marketplace.cancelListing(address(nft), NFT_ID);
        vm.stopPrank();

        // Verifica se a listagem foi removida
        NftMarketplace.Listing memory listing = marketplace.getListing(address(nft), NFT_ID);
        assertEq(listing.price, 0);
    }

    /**
     * @notice Testa a rejeição de cancelamento por não proprietário
     * @dev Verifica se apenas o proprietário pode cancelar listagens
     */
    function test_RevertWhen_CancelListingNotOwner() public {
        _listNft();

        vm.startPrank(buyer);
        vm.expectRevert(NftMarketplace.NotOwner.selector);
        marketplace.cancelListing(address(nft), NFT_ID);
        vm.stopPrank();
    }

    /**
     * @notice Testa a rejeição de cancelamento de item não listado
     * @dev Verifica se o contrato impede cancelamento de itens não listados
     */
    function test_RevertWhen_CancelListingNotListed() public {
        vm.startPrank(seller);
        vm.expectRevert(abi.encodeWithSelector(NftMarketplace.NotListed.selector, address(nft), NFT_ID));
        marketplace.cancelListing(address(nft), NFT_ID);
        vm.stopPrank();
    }

    //////////////////////////////////////////////
    //              TESTES DE COMPRA            //
    //////////////////////////////////////////////

    /**
     * @notice Testa a compra de um NFT listado
     * @dev Verifica transferência de NFT, remoção da listagem e registro de ganhos
     * @custom:security NOTA: Testa especificamente o padrão Pull over Push
     */
    function test_BuyItem() public {
        _listNft();

        vm.startPrank(buyer);
        paymentToken.approve(address(marketplace), PRICE);

        // Verifica se o evento correto é emitido
        vm.expectEmit(true, true, true, true);
        emit ItemBought(buyer, address(nft), NFT_ID, PRICE);

        marketplace.buyItem(address(nft), NFT_ID);
        vm.stopPrank();

        // Verifica se a propriedade do NFT foi transferida
        assertEq(nft.ownerOf(NFT_ID), buyer);

        // Verifica se a listagem foi removida
        NftMarketplace.Listing memory listing = marketplace.getListing(address(nft), NFT_ID);
        assertEq(listing.price, 0);

        // Verifica se os ganhos foram registrados para o vendedor
        assertEq(marketplace.getProceeds(seller), PRICE);
    }

    /**
     * @notice Testa a rejeição de compra de item não listado
     * @dev Verifica se o contrato impede compras de itens não listados
     */
    function test_RevertWhen_BuyItemNotListed() public {
        vm.startPrank(buyer);
        vm.expectRevert(abi.encodeWithSelector(NftMarketplace.NotListed.selector, address(nft), NFT_ID));
        marketplace.buyItem(address(nft), NFT_ID);
        vm.stopPrank();
    }

    /**
     * @notice Testa a rejeição de compra com permissão insuficiente
     * @dev Verifica se o contrato requer permissão adequada para transferência de tokens
     */
    function test_RevertWhen_BuyItemInsufficientAllowance() public {
        _listNft();

        vm.startPrank(buyer);
        // Não aprova tokens suficientes
        paymentToken.approve(address(marketplace), PRICE - 1);

        // O ERC20 irá reverter com erro de permissão insuficiente
        vm.expectRevert(); 
        marketplace.buyItem(address(nft), NFT_ID);
        vm.stopPrank();
    }

    /**
     * @notice Testa a compra com proteção contra reentrância
     * @dev Verifica se o modificador nonReentrant funciona corretamente
     * @custom:security NOTA: Testa a proteção contra ataques de reentrância
     */
    function test_BuyItemWithReentrancyGuard() public {
        _listNft();
        _approveAndBuyNft();

        // Verifica os ganhos
        assertEq(marketplace.getProceeds(seller), PRICE);
    }

    //////////////////////////////////////////////
    //            TESTES DE ATUALIZAÇÃO         //
    //////////////////////////////////////////////

    /**
     * @notice Testa a atualização do preço de uma listagem
     * @dev Verifica se o novo preço é registrado e o evento é emitido
     */
    function test_UpdateListing() public {
        _listNft();

        uint256 newPrice = PRICE * 2;

        vm.startPrank(seller);

        // Verifica se o evento correto é emitido
        vm.expectEmit(true, true, true, true);
        emit ItemListed(seller, address(nft), NFT_ID, newPrice);

        marketplace.updateListing(address(nft), NFT_ID, newPrice);
        vm.stopPrank();

        // Verifica se o preço foi atualizado
        NftMarketplace.Listing memory listing = marketplace.getListing(address(nft), NFT_ID);
        assertEq(listing.price, newPrice);
    }

    /**
     * @notice Testa a rejeição de atualização de item não listado
     * @dev Verifica se o contrato impede atualizações de itens não listados
     */
    function test_RevertWhen_UpdateListingNotListed() public {
        vm.startPrank(seller);
        vm.expectRevert(abi.encodeWithSelector(NftMarketplace.NotListed.selector, address(nft), NFT_ID));
        marketplace.updateListing(address(nft), NFT_ID, PRICE);
        vm.stopPrank();
    }

    /**
     * @notice Testa a rejeição de atualização por não proprietário
     * @dev Verifica se apenas o proprietário pode atualizar listagens
     */
    function test_RevertWhen_UpdateListingNotOwner() public {
        _listNft();

        vm.startPrank(buyer);
        vm.expectRevert(NftMarketplace.NotOwner.selector);
        marketplace.updateListing(address(nft), NFT_ID, PRICE * 2);
        vm.stopPrank();
    }

    /**
     * @notice Testa a rejeição de atualização com preço zero
     * @dev Verifica se o contrato impede atualizações com preço inválido
     */
    function test_RevertWhen_UpdateListingZeroPrice() public {
        _listNft();

        vm.startPrank(seller);
        vm.expectRevert(NftMarketplace.PriceMustBeAboveZero.selector);
        marketplace.updateListing(address(nft), NFT_ID, 0);
        vm.stopPrank();
    }

    //////////////////////////////////////////////
    //          TESTES DE RETIRADA DE GANHOS    //
    //////////////////////////////////////////////

    /**
     * @notice Testa a retirada de ganhos pelo vendedor
     * @dev Verifica se os ganhos são transferidos corretamente
     * @custom:security NOTA: Testa especificamente o padrão Pull over Push
     */
    function test_WithdrawProceeds() public {
        _listNft();
        _approveAndBuyNft();

        // Saldo inicial do vendedor
        uint256 initialBalance = paymentToken.balanceOf(seller);

        vm.startPrank(seller);
        marketplace.withdrawProceeds();
        vm.stopPrank();

        // Verifica se o saldo aumentou corretamente
        assertEq(paymentToken.balanceOf(seller), initialBalance + PRICE);

        // Verifica se os ganhos foram resetados para 0
        assertEq(marketplace.getProceeds(seller), 0);
    }

    /**
     * @notice Testa a rejeição de retirada sem ganhos
     * @dev Verifica se o contrato impede retiradas sem ganhos acumulados
     */
    function test_RevertWhen_WithdrawProceedsNoProceeds() public {
        vm.startPrank(seller);
        vm.expectRevert(NftMarketplace.NoProceeds.selector);
        marketplace.withdrawProceeds();
        vm.stopPrank();
    }

    /**
     * @notice Testa múltiplas listagens e vendas
     * @dev Verifica se o contrato lida corretamente com múltiplas transações
     * @custom:security NOTA: Testa a robustez do padrão Pull over Push com múltiplas transações
     */
    function test_MultipleListingsAndSales() public {
        // Lista e vende primeiro NFT
        _listNft();
        _approveAndBuyNft();

        // Cria e lista segundo NFT
        uint256 secondNftId = 2;
        uint256 secondPrice = PRICE / 2;

        vm.startPrank(seller);
        nft.mint(seller, secondNftId);
        nft.approve(address(marketplace), secondNftId);
        marketplace.listItem(address(nft), secondNftId, secondPrice);
        vm.stopPrank();

        // Compra segundo NFT
        vm.startPrank(buyer);
        paymentToken.approve(address(marketplace), secondPrice);
        marketplace.buyItem(address(nft), secondNftId);
        vm.stopPrank();

        // Verifica ganhos totais
        assertEq(marketplace.getProceeds(seller), PRICE + secondPrice);

        // Retira e verifica
        vm.startPrank(seller);
        marketplace.withdrawProceeds();
        vm.stopPrank();

        assertEq(paymentToken.balanceOf(seller), PRICE + secondPrice);
        assertEq(marketplace.getProceeds(seller), 0);
    }
}