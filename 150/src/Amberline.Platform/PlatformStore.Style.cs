using System.Globalization;
using System.Net;

namespace Amberline.Platform;

public static partial class PlatformStore
{
    /// <summary>
    /// ITC Friz Quadrata with the Arial-family fallback. The font itself is never in this repository's output: the AIR companion on
    /// each PC converts it from that PC's own client (css/fonts.swf) and serves it on loopback port 8396 (<c>FrizFontServer.Port</c> in
    /// Amberline.AirCompanion; a check pins the two). NOT RETAIL: retail pages loaded Riot's own friz.ttf from the web; a browser that has
    /// no such local server (or an old runtime without @font-face) just shows the fallback.
    /// </summary>
    /// <summary>
    /// AIR 1.70's half of the store page bridge. Its parent frame (assets/htmlTemplates/parentFrame.html, 1.0.0.150 client) forwards
    /// <c>handleCdpBalance</c> to <c>childSandboxBridge.updateCdpBalance</c> and <c>handleCdpEntitlement</c> to
    /// <c>childSandboxBridge.markCdpPurchase</c>, and StoreHtmlView calls those two on every StoreAccountBalanceNotification
    /// (<c>{ip_balance, rp_balance}</c>, -1 when absent) and StoreFulfillmentNotification (<c>{item: {item_id: "champions_&lt;id&gt;" or
    /// "championsskin_&lt;id&gt;", is_owned, is_rented, ...}}</c>). 1.52 had neither call and reloaded the store at its champions or skins
    /// tab instead (LobbyController.refreshStoreView); 1.70 keeps that method but nothing calls it. Without these two functions every
    /// purchase push would end in a script error in the parent frame.
    /// NOT RETAIL: what retail's store page did with them is not recovered (its HTML was not archived). This server-rendered page shows
    /// ownership and balances from the server, so it reloads itself once (both pushes of one purchase coalesce), unless a purchase
    /// dialog is open: that dialog already shows the result and its Done link reloads the list.
    /// </summary>
    private const string CdpBridgeScript = """
        (function(){var b=window.childSandboxBridge,t=null;function refresh(){if(t){return;}t=window.setTimeout(function(){t=null;var d=document.getElementsByClassName?document.getElementsByClassName("dlg-wrap"):[];if(d.length===0){window.location.reload();}},250);}b.updateCdpBalance=function(data){refresh();};b.markCdpPurchase=function(data){refresh();};})();
        """;

    public const string FrizStack = "'ITC Friz Quadrata',Arial,Helvetica,sans-serif";
    public const string FrizFaceCss =
        "@font-face{font-family:'ITC Friz Quadrata';font-weight:normal;font-style:normal;src:url('http://127.0.0.1:8396/fonts/friz.ttf')}" +
        "@font-face{font-family:'ITC Friz Quadrata';font-weight:bold;font-style:normal;src:url('http://127.0.0.1:8396/fonts/friz-bold.ttf')}";

    /// <summary>
    /// The shared store page: markup frame and style sheet of the store of October 2013.
    /// Measured on recordings of the client at 1280x800, where the store frame is 1262x670 at x=10, y=83. Home, tabs and cards: the first week
    /// of patch 3.12 (https://www.youtube.com/watch?v=feH87hRilzU). Filter column, grid, "Item Unlocked!" and Purchases: the same store in March
    /// 2013 (cDyWbbdNKXU), whose filter column and cards the October recordings repeat (zfpQ5vubW8s). "Unlock With" panel: MBIL75RJxa4, scaled by
    /// 1.08. Runes: a 2015 recording (NPEi_Vi88mc) of the same page. Reconstruction: Codes and Purchase RP (no recording of 2013 found).
    /// The page has one size, as in the recordings: a smaller client window scrolls it. The art is the client's own, served from /store/img.
    /// Fonts: Arial for everything, ITC Friz Quadrata for the banner titles. The tabs and boxes are plain links and the layout is absolute,
    /// since the client's WebKit knows no newer layout and draws form controls in the system's style.
    /// </summary>
    private static string Layout(string title, string body, string bodyAttributes = "") => $$"""
        <!doctype html><html lang=en><head><meta charset=utf-8><meta name=viewport content="width=device-width">
        <title>Amberline store · {{WebUtility.HtmlEncode(title)}}</title>
        <style>
        html,body{margin:0;padding:0;background:#000}body{color:#fff;font:12px Arial,Helvetica,sans-serif}
        main,section,nav,aside,article{display:block}main{position:relative;width:1247px;height:666px;overflow:hidden}
        a{color:#5ebaf9;text-decoration:none}a:focus,button:focus,input:focus,select:focus{outline:0}img{border:0}form{margin:0}
        {{FrizFaceCss}}
        /* tabs: navigation_tab_2.png holds active 49, normal 49, hover 49, gold 50, gold hover 49, green 49, green hover 49 */
        .store-nav{position:absolute;top:7px;left:5px;width:145px;z-index:2}
        .store-tab,.store-rp-link,.store-gift-link{position:relative;left:4px;display:block;width:123px;height:50px;padding:0 0 0 12px;background:url('/store/img/layout/navigation_tab_2.png') 0 -49px no-repeat;color:#b3bfcc;font:14px/46px Arial,Helvetica,sans-serif;white-space:nowrap}
        .store-tab{height:49px;margin-bottom:1px}.store-tab:hover{background-position:0 -98px;color:#fff}
        .store-tab.active{left:0;width:126px;padding-left:15px;background-position:0 0;color:#fff;text-shadow:0 0 6px #3f9fe0}
        .store-rp-link{height:49px;margin-bottom:7px;background-position:0 -147px;color:#e0c3a4}.store-rp-link:hover,.store-rp-link.active{background-position:0 -197px;color:#fff}
        .store-gift-link{height:49px;margin-bottom:1px;background-position:0 -246px;color:#b9cdb9}.store-gift-link:hover{background-position:0 -295px;color:#fff}.store-gift-link.active{left:0;width:126px;padding-left:15px;background-position:0 -295px;color:#fff}
        .store-panel{position:absolute;top:4px;left:145px;width:1091px;height:655px;border:1px solid #232c39;background:#08111a;-webkit-border-radius:3px;border-radius:3px;overflow:hidden}
        ::-webkit-scrollbar{width:14px;background:#000}::-webkit-scrollbar-track{background:#02060b}::-webkit-scrollbar-thumb{background:#071a2c;border:1px solid #1d3d5a;-webkit-border-radius:3px}
        /* filter column */
        .filter-panel{position:absolute;top:13px;left:12px;width:158px}
        .filter-block{position:relative;width:156px;margin:0 0 4px;padding:55px 0 11px;background:#05060a;border:1px solid #28384a}.search-block{height:30px;padding-bottom:0}
        .block-head{position:absolute;top:0;left:14px;display:block;width:128px;height:55px;margin:0;padding:0;border:0;background:url('/store/img/layout/filterbutton_off.jpg') 0 0 no-repeat;color:#fff;font:12px Arial,Helvetica,sans-serif;text-align:center}
        .search-block .block-head{background-image:url('/store/img/layout/searchbutton_off.jpg');cursor:pointer}.order-block .block-head{background-image:url('/store/img/layout/sortbutton_off.jpg')}
        .block-head span{position:absolute;top:35px;left:0;width:126px;line-height:15px;text-align:center}
        .search-box{position:absolute;top:54px;left:14px;width:115px;height:15px;margin:0;padding:4px 5px;background:#000;border:1px solid #2b333d;-webkit-border-radius:0;color:#fff;font:14px/15px Arial,Helvetica,sans-serif;-webkit-appearance:none}
        .check{position:relative;display:block;height:19px;margin:0 0 0 16px;padding:0 0 0 20px;color:#b4bfca;font:bold 10px/18px Arial,Helvetica,sans-serif;letter-spacing:.2px;white-space:nowrap;overflow:hidden}
        .check:hover{color:#fff}.check i{position:absolute;top:2px;left:0;width:14px;height:14px;background:url('/store/img/layout/checkbox.gif') 0 -14px no-repeat}.check.on i{background-position:0 0}
        /* updown.gif: down, up, empty */
        .check.order i{background-image:url('/store/img/layout/updown.gif');background-position:0 -28px}.check.order.on i{background-position:0 -14px}.check.order.down.on i{background-position:0 0}
        .filter-label{display:block;height:16px;margin:0 0 0 15px;color:#2f8fd0;font:12px/14px Arial,Helvetica,sans-serif}
        .tier{position:relative;display:block;width:114px;height:24px;margin:4px 0 7px 14px}.tier select{display:block;width:114px;height:24px;margin:0;padding:2px 24px 2px 4px;-webkit-appearance:none;-webkit-border-radius:0;border-radius:0;background:#000;border:2px solid #77736b;color:#fff;font:bold 10px Arial,Helvetica,sans-serif}.tier option{background:#000;color:#fff}
        .tier i{position:absolute;top:2px;right:2px;width:19px;height:10px;border-top:5px solid #a5a5a5;border-bottom:5px solid #a5a5a5;background:url('/store/img/layout/downBtn.png') 0 0 no-repeat;pointer-events:none}
        /* catalog grid */
        .catalog-scroll{position:absolute;top:7px;left:186px;width:884px;height:634px;overflow-x:hidden;overflow-y:auto}
        .products{width:870px;padding:7px 0 0;overflow:hidden}.product{float:left;width:160px;margin:0 12px 13px 0}
        .card-body{position:relative;width:158px;height:212px;border:1px solid #16202b;background:#000 url('/store/img/layout/newitemcard.jpg') 0 0 no-repeat;-webkit-border-radius:4px;border-radius:4px;overflow:hidden;text-align:center}
        .product .card-body:hover{border-color:#1b76bd;-webkit-box-shadow:0 0 3px #1b76bd;box-shadow:0 0 3px #1b76bd}.dlg-card .card-body:hover{border-color:#16202b;-webkit-box-shadow:none;box-shadow:none}
        .card-art{position:absolute;top:1px;left:1px;display:block;width:156px;height:210px}
        .card-title{position:absolute;top:0;left:0;width:158px;height:53px;background:url('/store/img/layout/cardoverlay_top.png') 50% 0 no-repeat;color:#fff;font:12px/19px Arial,Helvetica,sans-serif;white-space:nowrap;overflow:hidden}
        .card-info{position:absolute;top:0;left:0;display:block;width:158px;height:166px;z-index:2}
        .card-footer{position:absolute;left:0;bottom:0;display:block;width:158px;height:46px;background:#000;background:rgba(0,0,0,.8)}
        .card-footer .price{position:absolute;top:4px;left:0;width:158px}
        .card-footer .card-action{position:absolute;top:20px;left:26px}
        .card-action{display:block;width:106px;height:22px;background:#071a30;background:-webkit-gradient(linear,left top,left bottom,from(#24364a),color-stop(.48,#13233a),color-stop(.52,#04152c),to(#06203c));-webkit-box-shadow:inset 0 1px 0 #38485a;box-shadow:inset 0 1px 0 #38485a;-webkit-border-radius:2px;border-radius:2px;color:#a9b8c6;font:13px/20px Arial,Helvetica,sans-serif;text-align:center}
        a.card-action:hover{color:#fff;background:#0b2b50;background:-webkit-gradient(linear,left top,left bottom,from(#33506e),color-stop(.48,#1c3a5c),color-stop(.52,#0a2a50),to(#0d3866))}
        .card-footer.off .price,.card-footer.off .card-action{opacity:.2}.state{color:#1f86cf}.card-footer .state{position:absolute;top:13px;left:0;width:158px;font:11px/16px Arial,Helvetica,sans-serif}.card-footer .state.owned{color:#fff;font-size:12px}
        .price{display:block;height:15px;color:#fff;font:12px/15px Arial,Helvetica,sans-serif;white-space:nowrap}.price img{width:13px;height:13px;margin:0 3px 0 0;vertical-align:-3px}.pr-or{margin:0 5px;color:#8c96a0;font-size:10px}.pr-ip.short{color:#e0161c}.price s{color:#8a96a3}
        .icon-card .card-art{background:50% 58% no-repeat}
        .rune-card .card-body{height:178px;background:#000}.rune-header{position:absolute;top:2px;left:0;display:block;width:158px;height:64px;overflow:hidden}
        .rune-card .card-title{position:static;display:block;height:auto;max-height:26px;background:none;color:#8398ab;font:11px/13px Arial,Helvetica,sans-serif;white-space:normal}
        .rune-effect{display:block;color:#fff;font:11px/14px Arial,Helvetica,sans-serif}.rune-art{position:absolute;top:56px;left:39px;width:80px;height:80px}
        .rune-card .card-info{height:138px}.rune-card .card-footer{height:40px;background:none}.rune-card .card-footer .card-action{top:0}.rune-card .card-footer .price{top:23px}.rune-card .card-footer .state{top:4px}
        .empty{padding:40px 12px;color:#a3b0bd;text-align:center}
        /* home */
        .home-hero{position:absolute;top:11px;left:10px;width:774px;height:345px;border:2px solid #14213f;background:#000;overflow:hidden}
        .promo-slide{display:none;position:absolute;top:0;left:0;width:774px;height:345px}.promo-slide.on{display:block}
        .promo-splash{position:absolute}
        .promo-shade{position:absolute;top:0;width:330px;height:345px;background:-webkit-gradient(linear,left top,right top,from(#000),color-stop(.4,rgba(0,0,0,.7)),to(rgba(0,0,0,0)))}
        .promo-kicker{position:absolute;top:41px;left:29px;color:#4fb5ea;font:23px/26px 'Gill Sans','Gill Sans MT',Arial,Helvetica,sans-serif}
        .promo-title{position:absolute;top:64px;left:27px;margin:0;color:#ececec;font:normal 64px/52px {{FrizStack}};letter-spacing:-2px;white-space:nowrap;text-shadow:1px 2px 3px #000}.promo-title span{display:block;height:52px;overflow:visible}
        .promo-text{position:absolute;top:178px;left:29px;margin:0;color:#e6e6e6;font:14px/18px Arial,Helvetica,sans-serif;white-space:nowrap}
        .promo-button{position:absolute;top:275px;left:28px;display:block;width:174px;height:45px;border:1px solid #b35c22;background:#9a3d06;background:-webkit-gradient(linear,left top,left bottom,from(#ad5319),color-stop(.5,#a04a12),color-stop(.51,#8c3300),to(#8c3300));-webkit-border-radius:6px;border-radius:6px;color:#fff;font:19px/44px 'Gill Sans','Gill Sans MT',Arial,Helvetica,sans-serif;text-align:center}.promo-button:hover{background:#bb571a}
        .promo-pager{position:absolute;right:4px;bottom:7px}.promo-pager a{float:left;display:block;width:24px;height:24px;margin:0 0 0 3px;border:1px solid #1d3b57;background:#040a12;color:#2b638c;font:bold 13px/24px Arial,Helvetica,sans-serif;text-align:center}.promo-pager a.on,.promo-pager a:hover{border-color:#5f7fb5;color:#8fb8ef}
        .bn-panel{position:absolute;top:0;height:345px;overflow:hidden;border-right:1px solid #111;-webkit-transform:skewX(-8deg);transform:skewX(-8deg);-webkit-transform-origin:0 50%;transform-origin:0 50%}
        .bn-panel img{position:absolute;top:-48px;-webkit-transform:skewX(8deg);transform:skewX(8deg)}
        .bn1{left:140px;width:304px}.bn1 img{top:-60px;left:-26px;width:340px;height:618px}.bn2{left:445px;width:173px}.bn2 img{top:-30px;left:-40px;width:240px;height:436px}.bn3{left:619px;width:200px}.bn3 img{top:-30px;left:-40px;width:240px;height:436px}
        .promo-off{position:absolute;top:23px;left:0;width:330px;height:68px;background:-webkit-gradient(linear,left top,right top,from(#0b64ad),color-stop(.4,#0a559a),to(rgba(5,40,80,0)));color:#06243f}
        .promo-off b{position:absolute;top:0;left:27px;font:bold 60px/70px Arial,Helvetica,sans-serif;letter-spacing:-3px}.promo-off i{position:absolute;top:12px;left:96px;font:bold 29px/28px Arial,Helvetica,sans-serif}.promo-off u{position:absolute;top:43px;left:95px;font:bold 15px/20px Arial,Helvetica,sans-serif;text-decoration:none}
        .promo-expires{position:absolute;top:118px;left:29px;color:#4fa3d8;font:bold 13px/18px 'Gill Sans','Gill Sans MT',Arial,Helvetica,sans-serif;letter-spacing:.5px}
        .promo-title.sale{top:136px;font-size:45px;line-height:36px;letter-spacing:-1px}.promo-title.sale span{height:36px}.promo-text.sale{top:217px}.promo-shade.sale{left:100px;width:260px}
        .home-panel{position:absolute;border:1px solid #0d1a26;background:#040d16}.home-panel h2{height:31px;margin:0;padding:0 0 0 10px;background:url('/store/img/layout/header_bg4.jpg') 0 0 no-repeat;-webkit-background-size:100% 29px;background-size:100% 29px;color:#dcecf8;font:bold 14px/32px Arial,Helvetica,sans-serif}
        .home-box{position:relative;margin:0 3px;border:1px solid #101c2a;background:#02060b}
        .home-whats-new{top:366px;left:9px;width:778px;height:275px}.home-whats-new .home-box{height:239px;margin:0;border-left:0;border-right:0}.featured-card{position:absolute;top:12px;left:26px}.featured-card .product{margin:0}
        .featured-card+.featured-card{left:210px}.featured-card+.featured-card+.featured-card{left:394px}.featured-card+.featured-card+.featured-card+.featured-card{left:578px}
        .home-sidebar{position:absolute;top:10px;left:800px;width:285px}.home-feature{position:relative;height:130px;margin-bottom:7px}.home-feature h2{padding-left:15px}.sidebar-feature{height:95px}
        .home-sidebar .sidebar-art{position:absolute;top:4px;left:5px;display:block;width:84px;height:85px;border:1px solid #16222f;overflow:hidden}.sidebar-art img{display:block;width:85px;height:114px;margin:-11px 0 0}
        .home-sidebar strong{position:absolute;top:9px;left:95px;width:178px;font:12px/15px Arial,Helvetica,sans-serif;text-align:center}
        .sidebar-feature .price{position:absolute;top:46px;left:95px;width:178px;text-align:center}.sidebar-feature .card-action{position:absolute;top:65px;left:131px}.sidebar-feature .state{position:absolute;top:66px;left:95px;width:178px;text-align:center}
        .home-sellers{position:relative;height:353px}.home-sellers .home-box{height:318px}.sidebar-product{position:relative;height:64px;top:7px}
        .home-sellers .sidebar-art{top:0;left:8px;width:45px;height:45px}.home-sellers .sidebar-art img{width:45px;height:61px;margin:-3px 0 0}.home-sellers .sidebar-art img.icon{height:45px;margin:0}
        .home-sellers strong{top:2px;left:64px;text-align:left}.home-sellers .state{position:absolute;top:17px;left:64px;color:#4a80cf;font:11px/14px Arial,Helvetica,sans-serif}.home-sellers .price{position:absolute;top:31px;left:64px}
        /* purchases */
        .refund-credits{position:absolute;top:243px;left:0;width:156px;line-height:15px;text-align:center}.refund-credits b:first-child{display:block}
        .history-link{position:absolute;left:1px;width:156px;line-height:16px;text-align:center}.history-link.rp{top:464px}.history-link.gifts{top:524px}.history-link span{display:block;width:157px;height:29px;margin-top:1px;background:url('/store/img/layout/thinBtnLong.png') 0 -58px no-repeat;color:#ccc;font:12px/26px Arial,Helvetica,sans-serif}
        .purchase-head{position:absolute;top:16px;left:185px;width:850px;height:32px;background:#050d16}.purchase-head span{height:26px;margin-top:4px;line-height:27px}.purchase-head span+span{border-left:1px solid #141e29;margin-left:-1px}
        .purchase-scroll{position:absolute;top:52px;left:185px;width:885px;height:589px;overflow-x:hidden;overflow-y:auto}
        .purchase-row{width:850px;height:64px;border-top:8px solid #0d0e1a;background:#01040a;background:-webkit-gradient(linear,left top,left bottom,from(#01030a),to(#02060f))}
        .purchase-head span,.purchase-row span{float:left;display:block;overflow:hidden;text-align:center;white-space:nowrap}.purchase-row span{height:64px;line-height:56px}
        .c1{width:69px}.c2{width:101px}.c3{width:227px}.c4{width:130px}.c5{width:99px}.c6{width:111px}.c7{width:113px}.purchase-row .c1{line-height:0}.c1 img{width:45px;height:61px;margin-top:-3px;-webkit-border-radius:3px;border-radius:3px}.c1 img.small{width:45px;height:45px;margin-top:5px}.purchase-row .c7{color:#8c96a0}
        /* gifts, codes, Purchase RP */
        .gift-steps{position:absolute;top:53px;left:9px;width:1073px;height:30px;background:#5c0000;background:url('/store/img/layout/g-nav_generic.png') 0 -41px}.gift-steps span{position:absolute;top:-1px;left:22px;width:204px;height:31px;background:#8a0004;color:#eee;font:13px/31px Arial,Helvetica,sans-serif;text-align:center}
        .gift-text{position:absolute;top:120px;left:27px;margin:0;font-size:15px}
        .store-codes .store-panel{background:#000 url('/store/img/layout/codesbg.jpg') 50% 0 no-repeat}
        .page-box{position:absolute;padding:14px 18px;border:1px solid #28384a;background:#02070d;background:rgba(0,4,9,.88);color:#c9d3df;line-height:18px}.page-box h1{margin:0 0 8px;color:#dcecf8;font:bold 14px/20px Arial,Helvetica,sans-serif}.page-box p{margin:8px 0}
        .code-panel{top:440px;left:290px;width:474px}.code-panel input[type=text]{width:220px;height:16px;margin:0 8px;padding:4px 5px;background:#000;border:1px solid #2b333d;color:#fff;font:13px Arial,Helvetica,sans-serif}
        .code-panel button{height:26px;padding:0 14px;border:1px solid #2c4a6b;background:#0b2b50;color:#fff;font:12px Arial,Helvetica,sans-serif;cursor:pointer}
        .rp-panel{top:30px;left:30px;width:560px}.rp-panel strong{color:#edce87;font-size:18px}
        /* unlock dialog: the window is 531x510 like the client's purchase_background2.png */
        .dlg-wrap{position:absolute;top:0;left:0;width:1247px;height:666px;background:#000;background:rgba(0,0,0,.66);z-index:20}
        .dlg{position:absolute;left:341px;top:92px;width:531px;height:510px;border:2px solid #57574f;-webkit-border-radius:4px;border-radius:4px;background:#0c0c0c;background:-webkit-gradient(linear,left top,left bottom,from(#2b2b2b),to(#060606));-webkit-box-shadow:0 0 18px #000;box-shadow:0 0 18px #000}
        .dlg-title{position:absolute;top:16px;left:14px;color:#2f8fd0;font:14px/18px Arial,Helvetica,sans-serif}
        .dlg-close{position:absolute;top:9px;right:9px;display:block;width:20px;height:20px;background:url('/store/img/layout/close_button.png') 0 0 no-repeat}.dlg-close:hover{background-position:0 -20px}
        .dlg-card{position:absolute;top:22px;left:185px;width:160px;height:214px}.dlg-card .card-footer .price{top:14px}.dlg-card .rune-card .card-footer .price{top:10px}
        .dlg-table{position:absolute;top:290px;width:148px;height:172px;border:1px solid #5a1618;-webkit-border-radius:2px;border-radius:2px;background:#171312 url('/store/img/layout/purchase_bg.png') 50% 75% no-repeat;overflow:hidden}
        .dlg-table.ip{border-color:#1b3a55;background:#0c1216 url('/store/img/layout/purchase_bg2.png') 50% 75% no-repeat}.dlg-table.left{left:96px}.dlg-table.right{left:286px}.dlg-table.only{left:190px}
        .dlg-table span{position:absolute;display:block;color:#e8e8e8}.dlg-table .dlg-with{top:0;left:0;width:148px;height:33px;padding-top:4px;background:#42090d;font:12px/15px Arial,Helvetica,sans-serif;text-align:center}.dlg-table.ip .dlg-with{background:#0c2a45}
        .dlg-table .dlg-label{left:6px;font:10px/14px Arial,Helvetica,sans-serif}.l1{top:42px}.l2{top:67px}.l3{top:97px}
        .dlg-table .dlg-bal,.dlg-table .dlg-price,.dlg-table .dlg-rem{right:6px;font:12px/16px Arial,Helvetica,sans-serif;text-align:right}.dlg-table .dlg-bal{top:42px}.dlg-table .dlg-price{top:69px}.dlg-table .dlg-minus{top:68px;right:47px;font:bold 14px/14px Arial,Helvetica,sans-serif}
        .dlg-table .dlg-rem{top:91px;left:4px;padding-top:6px;border-top:1px solid #777}.dlg-table .dlg-rem.neg{color:#e0161c}
        .dlg-button{display:block;height:38px;margin:0;padding:0;border:0;background:url('/store/img/layout/purchase_buttons_2.png') 0 0 repeat-x;color:#d5e2ee;font:14px/37px Arial,Helvetica,sans-serif;cursor:pointer;overflow:hidden}
        .dlg-button i,.dlg-button b{position:absolute;top:0;display:block;height:38px;background:url('/store/img/layout/purchase_buttons_2.png') 0 -114px no-repeat}.dlg-button i{left:0;width:11px}.dlg-button b{right:0;width:39px;background-position:0 -152px}
        .dlg-table .dlg-unlock{position:absolute;top:122px;left:22px;width:104px;padding:0 36px 0 0;background-position:0 0;text-align:center;-webkit-border-radius:0;border-radius:0;-webkit-box-sizing:border-box;box-sizing:border-box}
        .dlg-table.ip .dlg-unlock b{width:34px;background-position:-41px -152px}
        .dlg-button:hover{background-position:0 -38px;color:#fff}.dlg-button:hover i{background-position:-11px -114px}.dlg-button:hover b,.dlg-table .dlg-unlock:hover b{background-position:0 -190px}.dlg-table.ip .dlg-unlock:hover b{background-position:-41px -190px}.dlg-table .dlg-unlock:hover{background-position:0 -38px}
        .dlg-table .dlg-unlock.off{background-position:0 -76px;color:#ccc;cursor:default}.dlg-unlock.off i{background-position:-22px -114px}.dlg-table .dlg-unlock.off b{background-position:0 -228px}.dlg-table.ip .dlg-unlock.off b{background-position:-41px -228px}
        .dlg-qty{position:absolute;top:250px;left:0;width:531px;color:#c9d3df;font:bold 11px/20px Arial,Helvetica,sans-serif;text-align:center}.dlg-qty select{width:46px;height:20px;margin-left:6px;padding:1px 22px 1px 4px;-webkit-appearance:none;-webkit-border-radius:0;border-radius:0;background:#000 url('/store/img/layout/downBtn.png') 100% 0 no-repeat;color:#fff;border:1px solid #28445f;font:11px Arial,Helvetica,sans-serif;vertical-align:middle}.dlg-qty select option{background:#000;color:#fff}
        .dlg-banner{position:absolute;top:270px;left:0;width:531px;color:#fff;font:bold 15px/20px Arial,Helvetica,sans-serif;text-align:center}.dlg-note{position:absolute;top:298px;left:80px;width:371px;color:#d6dde5;font:13px/18px Arial,Helvetica,sans-serif;text-align:center}
        .dlg.done{background:#000 url('/store/img/layout/purchase_background2.png') 0 0 no-repeat}.dlg-head{position:absolute;top:13px;left:12px;color:#ff0;font:bold 32px/38px Arial,Helvetica,sans-serif}.dlg-copy{position:absolute;top:59px;left:20px;width:490px;color:#fff;font:12px/15px Arial,Helvetica,sans-serif}
        .dlg-done{position:absolute;top:461px;left:222px;width:87px;text-align:center}.dlg-done b,.dlg-done:hover b{width:4px}.dlg-done b{background-position:-36px -152px}.dlg-done:hover b{background-position:-36px -190px}
        </style></head>
        <body onload="storeLoaded()"{{bodyAttributes}}><main>{{body}}</main><script type="text/javascript">{{StoreScript}}{{CdpBridgeScript}}storeFocusCard();</script></body></html>
        """;

    // Both prices of an item: "RP 975 OR IP 6300", with the sale's regular RP price struck through. The IP price turns
    // red when the account cannot afford it; the RP price never does. Exact, from the 25 September 2011 store screenshots
    // (reference/air-pages-2011/store-screens-20110925) of an account with 640 RP and 568 IP: Champpage.PNG prints 975 RP in
    // white beside 6300 and 4800 IP in red, Skinpage.PNG prints 975 RP skins in white, Runepage.PNG prints 1025, 820 and 2050 IP
    // in red and 515, 410 and 205 IP in white. The 2010 captures (Shop_1, Shop_5) show no colour either. So both currencies do not
    // behave alike in retail, and the batch 96 note "a short RP balance never turns a card price red" is the retail rule.
    private static string FormatPrice(PlatformStoreItem item, PlatformEconomyState? economy = null)
    {
        var parts = new List<string>();
        if (item.RpPrice is int rp)
        {
            var regular = item.SalePercent > 0 && item.RegularRpPrice is int old
                ? $"<s>{old.ToString(CultureInfo.InvariantCulture)}</s> " : string.Empty;
            parts.Add($"<span class=pr-rp title=\"Riot Points\"><img src=\"/store/img/layout/rp_logo2.png\" alt=\"\">{regular}{rp.ToString(CultureInfo.InvariantCulture)}</span>");
        }
        if (item.IpPrice is int ip)
        {
            var short_ = economy is not null && economy.Ip < ip ? " short" : string.Empty;
            parts.Add($"<span class=\"pr-ip{short_}\" title=\"Influence Points\"><img src=\"/store/img/layout/ip_logo2.png\" alt=\"\">{ip.ToString(CultureInfo.InvariantCulture)}</span>");
        }
        return parts.Count == 0 ? "Unavailable" : string.Join("<span class=pr-or>OR</span>", parts);
    }
}
