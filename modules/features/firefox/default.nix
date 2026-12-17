{
    flake.nixosModules.firefox = {
        programs.firefox = {
            enable = true;

            preferences = {
                "browser.uidensity" = 1;
                "sidebar.verticalTabs" = true;
                "browser.bookmarks.showMobileBookmarks" = false;
                "browser.toolbars.bookmarks.visibility" = "never";

                "browser.download.useDownloadDir" = false;

                "browser.newtabpage.activity-stream.hideLogo" = true;
                "browser.newtabpage.activity-stream.showSponsored" = false;
                "browser.newtabpage.activity-stream.showSponsoredCheckboxes" = false;
                "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
                "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
                "browser.newtabpage.activity-stream.showWeather" = false;
                "browser.newtabpage.pinned" = "[]";
                "browser.newtabpage.activity-stream.default.sites" = "";

                "browser.urlbar.suggest.bookmark" = false;
                "browser.urlbar.suggest.engines" = false;
                "browser.urlbar.suggest.openpage" = false;
                "browser.urlbar.suggest.quickactions" = false;
                "browser.urlbar.suggest.quicksuggest.all" = false;
                "browser.urlbar.suggest.quicksuggest.sponsored" = false;
                "browser.urlbar.suggest.topsites" = false;

                "privacy.donottrackheader.enabled" = true;
                "privacy.globalprivacycontrol.enabled" = true;

                "network.dns.disablePrefetch" = true;
                "network.http.speculative-parallel-limit" = 0;
                "network.prefetch-next" = false;

                "media.videocontrols.picture-in-picture.video-toggle.enabled" = false;


                "dom.forms.autocomplete.formautofill" = true;

                "browser.uiCustomization.state" = builtins.toJSON {
                    placements = {
                        "widget-overflow-fixed-list" = [];
                        "unified-extensions-area" = [
                            "sponsorblocker_ajay_app-browser-action"
                        ];
                        "nav-bar" = [
                            "back-button"
                            "forward-button"
                            "stop-reload-button"
                            "vertical-spacer"
                            "urlbar-container"
                            "reset-pbm-toolbar-button"
                            "customizableui-special-spring5"
                            "_d7742d87-e61d-4b78-b8a1-b469842139fa_-browser-action"
                            "addon_darkreader_org-browser-action"
                            "ublock0_raymondhill_net-browser-action"
                            "unified-extensions-button"
                            "downloads-button"
                            "alltabs-button"
                            "smartwindow-group-tabs-button"
                            "ai-window-toggle"
                        ];
                        "toolbar-menubar" = [ "menubar-items" ];
                        "TabsToolbar" = [];
                        "vertical-tabs" = [ "tabbrowser-tabs" ];
                        "PersonalToolbar" = [
                            "import-button"
                            "personal-bookmarks"
                        ];
                    };
                    seen = [
                        "reset-pbm-toolbar-button"
                        "developer-button"
                        "screenshot-button"
                        "_762f9885-5a13-4abd-9c77-433dcd38b8fd_-browser-action"
                        "addon_darkreader_org-browser-action"
                        "_d7742d87-e61d-4b78-b8a1-b469842139fa_-browser-action"
                        "ublock0_raymondhill_net-browser-action"
                        "sponsorblocker_ajay_app-browser-action"
                        "smartwindow-group-tabs-button"
                        "ai-window-toggle"
                        "_react-devtools-browser-action"
                    ];
                    dirtyAreaCache = [
                        "nav-bar"
                        "vertical-tabs"
                        "PersonalToolbar"
                        "toolbar-menubar"
                        "TabsToolbar"
                        "unified-extensions-area"
                        "widget-overflow-fixed-list"
                    ];
                    currentVersion = 28;
                    newElementCount = 9;
                };

            };

            policies = {
                DisableFirefoxStudies = true;

                FirefoxHome = {
                    TopSites = false;
                };

                SearchEngines = {
                    Default = "DuckDuckGo";
                    Remove = [
                        "Bing"
                        "eBay"
                        "Wikipedia (en)"
                        "Perplexity"
                    ];
                };

                ExtensionSettings = let
                    moz = short: "https://addons.mozilla.org/firefox/downloads/latest/${short}/latest.xpi";
                in {
                    "uBlock0@raymondhill.net" = {
                        install_url = moz "ublock-origin";
                        installation_mode = "force_installed";
                    };
                    "addon@darkreader.org" = {
                        install_url = moz "darkreader";
                        installation_mode = "force_installed";
                    };
                    "sponsorBlocker@ajay.app" = {
                        install_url = moz "sponsorblock";
                        installation_mode = "force_installed";
                    };
                    "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {
                        install_url = moz "vimium-ff";
                        installation_mode = "force_installed";
                    };
                };
            };
        };
    };
}
