package aseer
{
    import flash.display.DisplayObject;
    import flash.display.DisplayObjectContainer;
    import flash.display.Graphics;
    import flash.display.InteractiveObject;
    import flash.display.Loader;
    import flash.display.LoaderInfo;
    import flash.display.SimpleButton;
    import flash.display.Sprite;
    import flash.display.StageAlign;
    import flash.display.StageQuality;
    import flash.display.StageScaleMode;
    import flash.events.Event;
    import flash.events.FocusEvent;
    import flash.events.IOErrorEvent;
    import flash.events.MouseEvent;
    import flash.events.SecurityErrorEvent;
    import flash.events.TimerEvent;
    import flash.events.UncaughtErrorEvent;
    import com.aseer.restart.RestartApp;
    import flash.filters.DropShadowFilter;
    import flash.filesystem.File;
    import flash.filesystem.FileMode;
    import flash.filesystem.FileStream;
    import flash.geom.Point;
    import flash.geom.Rectangle;
    import flash.net.SharedObject;
    import flash.net.URLLoader;
    import flash.net.URLLoaderDataFormat;
    import flash.net.URLRequest;
    import flash.net.URLRequestHeader;
    import flash.net.URLRequestMethod;
    import flash.system.ApplicationDomain;
    import flash.system.LoaderContext;
    import flash.text.Font;
    import flash.text.TextField;
    import flash.text.TextFieldType;
    import flash.text.TextFormat;
    import flash.text.TextFormatAlign;
    import flash.utils.ByteArray;
    import flash.utils.Dictionary;
    import flash.utils.Timer;
    import flash.utils.getTimer;

    [SWF(width="960", height="560", backgroundColor="#050F1D", frameRate="30")]
    public class App extends Sprite
    {
        private static const APP_VERSION:String = "1.0.12";
        private static const FONT:String = "AseerCJK";
        private static const SETTINGS_SO:String = "AseerSettings";
        private static const LOGIN_EVENT_NAMES:Array = [
            "show_server_list",
            "show_all_server_list",
            "connect_socket_error",
            "pwd_faild",
            "special_alarm"
        ];

        private var _settings:Object;
        private var _gameLoader:Loader;
        private var _gameDomain:ApplicationDomain;
        private var _clientDomain:ApplicationDomain;
        private var _loginView:LoginView;
        private var _featureMenu:FeatureMenu;
        private var _loginContent:DisplayObject;
        private var _loginDomain:ApplicationDomain;
        private var _loginManager:Object;
        private var _loginEventClass:Class;
        private var _loginFound:Boolean = false;
        private var _loginPoll:Timer;
        private var _authLoader:URLLoader;
        private var _authTimer:Timer;
        private var _entryTimer:Timer;
        private var _gameWatch:Timer;
        private var _preLoginWatch:Timer;
        private var _preLoginStarted:int = 0;
        private var _preLoginLastProgress:int = 0;
        private var _preLoginProgress:int = 0;
        private var _preLoginNoticeActive:Boolean = false;
        private var _preLoginAutoRestartAttempted:Boolean = false;
        private var _speedTimer:Timer;
        private var _autoTimer:Timer;
        private var _sweepTimer:Timer;
        private var _battleGuard:BattleAnimationGuard;
        private var _reapplyHideTimer:Timer;
        private var _busy:Boolean = false;
        private var _entering:Boolean = false;
        private var _serverSubmitted:Boolean = false;
        private var _gameReady:Boolean = false;
        private var _readyHandled:Boolean = false;
        private var _pendingAccount:String = "";
        private var _lastUid:uint = 0;
        private var _gameWatchStarted:int = 0;
        private var _loadNotice:LoadRecoveryNotice;
        private var _loadNoticeShown:Boolean = false;
        private var _loadNoticeMs:int = 45000;
        private var _restartingForLoad:Boolean = false;
        private var _noticePhase:String = "";
        private var _noticeError:String = "";
        private var _guideClickForwarding:Boolean = false;
        private var _guideInputTimer:Timer;
        private var _guideInputTarget:DisplayObject;
        private var _guideInputDisabled:Boolean = false;
        private var _resProxyInstalled:Boolean = false;
        private var _taomeeVmClass:Object;
        private var _taomeeVmInstance:Object;
        private var _speedBase:Number = NaN;
        private var _speedFlyBase:Number = NaN;
        private var _speedWalkClass:String = "";
        private var _speedLogged:Boolean = false;
        private var _speedFightWarned:Boolean = false;
        private var _speedActorWarned:Boolean = false;
        private var _serverSubmittedAt:int = 0;
        private var _lastOkClickAt:int = 0;
        private var _okClicks:int = 0;
        private var _wasInFight:Boolean = false;
        private var _recoverAt:int = 0;
        private var _recoverIssued:int = 0;
        private var _hideLogged:Boolean = false;
        private var _hideRescanCount:int = 0;
        private var _skillMissLogs:int = 0;
        private var _skillBlankLogs:int = 0;
        private var _petMissLogs:int = 0;
        private var _petBlankLogs:int = 0;
        private var _fontSweepCount:int = 0;
        private var _fontFixedLast:int = 0;
        private var _fontTfSeen:Dictionary = new Dictionary(true);
        private var _fontRegDone:Dictionary = new Dictionary(true);
        private var _fontRegPending:Dictionary = new Dictionary(true);
        private var _fontRegFailed:Dictionary = new Dictionary(true);
        private var _fontRegLoaders:Array = [];
        private var _lastAutoConfirmScanAt:int = 0;
        private var _virtualKeyboard:VirtualKeyboard;
        private var _lastKeyboardFocus:InteractiveObject;
        private var _lastSpeedMapId:int = -1;
        private var _lastSpeedInFight:Boolean = false;
        private var _toast:Sprite;
        private var _toastTimer:Timer;
        private var _loggedIn:Boolean = false;
        private var _loginDebugAt:int = 0;
        private var _diagTimer:Timer;
        private var _stubLoader:Loader;
        private var _stubIndex:int = 0;
        private var _pendingServer:Object;
        private var _serverDispatchTimer:Timer;
        private var _sessionHex:String = "";
        private var _entryRetryCount:int = 0;
        private var _retryTimer:Timer;
        private var _mcMarkerLogged:Boolean = false;
        private var _lastDomainProbe:int = 0;
        private var _battleDllLoader:Object;
        private var _battleDllRetry:int = 0;
        private var _battleDllRetryTimer:Timer;
        private var _toolbarRoot:DisplayObject;
        private var _toolbarButtons:Object;
        private var _toolbarRects:Object;
        private var _toolbarHoverId:String = "";
        private var _toolbarListenerReady:Boolean = false;
        private var _toolbarLogs:int = 0;
        private var _hudHitLayer:Sprite;
        private var _hudHitTimer:Timer;
        private var _hudHitRects:Array = [];
        private var _hudHitSignature:String = "";
        private static const STUB_FILES:Array = ["app:/StubAnalytics.swf", "app:/StubMCLoader.swf"];

        public function App()
        {
            super();
            AppLog.log("==== Aseer " + APP_VERSION + " boot ====");
            initStage();
            try
            {
                Font.registerFont(AseerFonts);
            }
            catch (e2:Error)
            {
                AppLog.log("font register failed: " + e2.message);
            }
            loadSettings();
            buildUi();
            startLoginPoll();
            loadGameClient();
        }

        // ------------------------------------------------------------------ //
        // 初始化
        // ------------------------------------------------------------------ //
        private function initStage():void
        {
            try
            {
                stage.scaleMode = StageScaleMode.NO_SCALE;
                stage.align = StageAlign.TOP_LEFT;
                // 移动端使用 MEDIUM，比 HIGH 更省 GPU，文本和矢量仍保持平滑。
                stage.quality = StageQuality.MEDIUM;
                stage.stageFocusRect = false;
                stage.autoOrients = true;
                stage.setAspectRatio("landscape");
            }
            catch (e:Error)
            {
                AppLog.log("stage init warning: " + e.message);
            }
            AppLog.log("stage " + stage.stageWidth + "x" + stage.stageHeight + " cap=" + getTimer());
            stage.addEventListener(Event.RESIZE, onStageResize);
            try
            {
                loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onUncaught);
            }
            catch (e:*)
            {
            }
        }

        private function buildUi():void
        {
            _loginView = new LoginView(APP_VERSION);
            _loginView.onSubmit = onLoginSubmit;

            _gameLoader = new Loader();
            addChild(_gameLoader);
            // 官方 Loading 会被 addChild 到 Stage，因此登录层也直接放到 Stage 并保持最上层。
            stage.addChild(_loginView);
            _loginView.layout(stage.stageWidth > 0 ? stage.stageWidth : 960,
                              stage.stageHeight > 0 ? stage.stageHeight : 560);
        }

        private function loadGameClient():void
        {
            _stubIndex = 0;
            loadNextStub();
        }

        /**
         * AIR 移动端缺少浏览器环境的部分接口。先在共同域中加载兼容层，
         * 再启动官方 Client；先定义的类优先，从而避免官方 DLL 的初始化空引用。
         */
        private function loadNextStub():void
        {
            if (_stubIndex >= STUB_FILES.length)
            {
                loadClientSwf();
                return;
            }
            var url:String = String(STUB_FILES[_stubIndex]);
            _stubIndex++;
            try
            {
                _gameDomain = ApplicationDomain.currentDomain;
                var context:LoaderContext = new LoaderContext(false, _gameDomain);
                context.allowCodeImport = true;
                _stubLoader = new Loader();
                _stubLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, onStubLoaded);
                _stubLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, onStubError);
                _stubLoader.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR, onStubError);
                _stubLoader.load(new URLRequest(url), context);
            }
            catch (e:Error)
            {
                AppLog.log("load stub failed " + url + ": " + e.message);
                loadNextStub();
            }
        }

        private function onStubLoaded(e:Event):void
        {
            AppLog.log("stub loaded index=" + (_stubIndex - 1));
            loadNextStub();
        }

        private function onStubError(e:Event):void
        {
            AppLog.log("stub load error index=" + (_stubIndex - 1) + " type=" + e.type);
            loadNextStub();
        }

        private function loadClientSwf():void
        {
            try
            {
                // 与官方 Client 共享当前 ApplicationDomain，使 Loader.prototype 的代码导入补丁
                // 对 DLLLoader 生效；我们自己的类与官方启动器类没有重名。
                _gameDomain = ApplicationDomain.currentDomain;
                var context:LoaderContext = new LoaderContext(false, _gameDomain);
                context.allowCodeImport = true;
                _gameLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, onGameClientLoaded);
                _gameLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, onGameClientError);
                _gameLoader.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR, onGameClientError);
                _gameLoader.load(new URLRequest("app:/Client.swf"), context);
            }
            catch (e:Error)
            {
                AppLog.log("load game client failed: " + e.message);
                if (_loginView != null)
                {
                    _loginView.showError("游戏内核加载失败，请重新打开应用。");
                }
            }
        }

        private function onGameClientError(e:Event):void
        {
            AppLog.log("game client load error: " + e.type);
            if (_loginView != null)
            {
                _loginView.showError("游戏内核加载失败，请重新打开应用。");
            }
        }

        private function startDiagHeartbeat():void
        {
            _diagTimer = new Timer(3000);
            _diagTimer.addEventListener(TimerEvent.TIMER, function(e:TimerEvent):void
            {
                var p:String = "none";
                try
                {
                    if (_loginContent != null)
                    {
                        p = (_loginContent.parent == null ? "null" : "yes") + "/" + (_loginContent.stage == null ? "null" : "yes");
                    }
                }
                catch (he:Error)
                {
                    p = "err";
                }
                AppLog.log("hb found=" + _loginFound + " content=" + (_loginContent != null) + " p/s=" + p +
                           " busy=" + _busy + " entering=" + _entering + " ready=" + (_loginView != null));
            });
            _diagTimer.start();
        }

        private function onGameClientLoaded(e:Event):void
        {
            try
            {
                _clientDomain = _gameLoader.contentLoaderInfo.applicationDomain;
            }
            catch (ce:Error)
            {
                _clientDomain = _gameDomain;
            }
            try
            {
                LoaderInfo(e.target).uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onUncaught);
            }
            catch (ue:*)
            {
            }
            _taomeeVmClass = classInAnyDomain("com.taomee.plugins.versionManager.TaomeeVersionManager");
            AppLog.log("game client loaded; taomeeVm=" + (_taomeeVmClass != null));
            installClientTrace();
            startPreLoginWatch();
            try
            {
                if (_gameLoader.content is DisplayObject)
                {
                    _gameLoader.content.scrollRect = new Rectangle(0, 0, 960, 560);
                }
            }
            catch (re:Error)
            {
            }
            enforceLoginViewport();
            if (_loginView != null)
            {
                _loginView.layout(stage.stageWidth, stage.stageHeight);
            }
        }

        private function onStageResize(e:Event):void
        {
            if (_loginView != null)
            {
                enforceLoginViewport();
                _loginView.layout(stage.stageWidth, stage.stageHeight);
            }
            else if (_loggedIn)
            {
                ensureGameViewport();
            }
        }

        private function enforceLoginViewport():void
        {
            if (stage == null)
            {
                return;
            }
            if (stage.scaleMode != StageScaleMode.NO_SCALE || stage.align != StageAlign.TOP_LEFT)
            {
                try
                {
                    stage.scaleMode = StageScaleMode.NO_SCALE;
                    stage.align = StageAlign.TOP_LEFT;
                    AppLog.log("login viewport noScale " + stage.stageWidth + "x" + stage.stageHeight);
                }
                catch (e:Error)
                {
                }
            }
        }

        private function ensureGameViewport():void
        {
            try
            {
                if (stage.scaleMode != StageScaleMode.SHOW_ALL)
                {
                    stage.scaleMode = StageScaleMode.SHOW_ALL;
                }
                if (stage.align != "")
                {
                    stage.align = "";
                }
            }
            catch (e:Error)
            {
            }
        }

        // ------------------------------------------------------------------ //
        // 官方登录模块与自有登录界面的衔接
        // ------------------------------------------------------------------ //
        private function startLoginPoll():void
        {
            _loginPoll = new Timer(150);
            _loginPoll.addEventListener(TimerEvent.TIMER, onLoginPoll);
            _loginPoll.start();
        }

        private function onLoginPoll(e:TimerEvent):void
        {
            if (_loginView != null)
            {
                enforceLoginViewport();
            }
            if (_loginFound)
            {
                if (_loginContent == null)
                {
                    return;
                }
                if (_loginContent.parent == null && _loginContent.stage == null)
                {
                    if (_entering)
                    {
                        onGameLoginSuccess();
                    }
                    else if (_busy)
                    {
                        _failLogin("登录界面已关闭，请重试。");
                    }
                }
                bringLoginToFront();
                return;
            }
            var found:DisplayObject = findLoginContent();
            if (found != null)
            {
                setupLoginInjection(found);
                return;
            }
            bringLoginToFront();
        }

        private function findLoginContent():DisplayObject
        {
            if (stage == null)
            {
                return null;
            }
            var queue:Array = [stage];
            var visited:int = 0;
            while (queue.length > 0 && visited < 12000)
            {
                var node:DisplayObject = queue.shift() as DisplayObject;
                visited++;
                if (node == null)
                {
                    continue;
                }
                if (node == _loginView)
                {
                    continue;
                }
                try
                {
                    if (node["startWebSessionLogin"] != null)
                    {
                        return node;
                    }
                }
                catch (e:Error)
                {
                }
                if (node is DisplayObjectContainer)
                {
                    var container:DisplayObjectContainer = node as DisplayObjectContainer;
                    var n:int = container.numChildren;
                    for (var i:int = 0; i < n; i++)
                    {
                        queue.push(container.getChildAt(i));
                    }
                }
            }
            return null;
        }

        private function bringLoginToFront():void
        {
            if (_loginView == null || stage == null || _loginView.parent != stage)
            {
                return;
            }
            try
            {
                var top:int = stage.numChildren - 1;
                if (top >= 0 && stage.getChildIndex(_loginView) != top)
                {
                    stage.setChildIndex(_loginView, top);
                }
            }
            catch (e:Error)
            {
            }
        }

        private function logLoadingDebug():void
        {
            if (stage == null || _loginView == null)
            {
                return;
            }
            var queue:Array = [stage];
            var texts:Array = [];
            var visited:int = 0;
            while (queue.length > 0 && visited < 8000)
            {
                var node:DisplayObject = queue.shift() as DisplayObject;
                visited++;
                if (node == null || node == _loginView)
                {
                    continue;
                }
                if (node is TextField)
                {
                    var value:String = (node as TextField).text;
                    if (value != null && value.length > 0)
                    {
                        value = value.replace(/[\r\n\t]+/g, " ").replace(/\s+/g, " ");
                        if (value.length > 48)
                        {
                            value = value.substr(0, 48) + "…";
                        }
                        if (texts.indexOf(value) < 0 && texts.length < 14)
                        {
                            texts.push(value);
                        }
                    }
                }
                if (node is DisplayObjectContainer)
                {
                    var c:DisplayObjectContainer = node as DisplayObjectContainer;
                    var n:int = c.numChildren;
                    for (var i:int = 0; i < n; i++)
                    {
                        queue.push(c.getChildAt(i));
                    }
                }
            }
            AppLog.log("loading debug texts=" + texts.join(" | "));
        }

        private function setupLoginInjection(login:DisplayObject):void
        {
            _loginContent = login;
            _loginFound = true;
            try
            {
                _loginDomain = login.loaderInfo.applicationDomain;
            }
            catch (le:Error)
            {
                _loginDomain = null;
            }
            _loginManager = classInAnyDomain("com.robot.login.manager.LoginManager");
            try
            {
                _loginEventClass = classInAnyDomain("com.robot.login.events.LoginEvent") as Class;
            }
            catch (ce:Error)
            {
                _loginEventClass = null;
            }
            var canLogin:Boolean = false;
            try
            {
                canLogin = _loginContent["startWebSessionLogin"] != null;
            }
            catch (fe:Error)
            {
                canLogin = false;
            }
            if (!canLogin)
            {
                AppLog.log("login component has no startWebSessionLogin");
                if (_loginView != null)
                {
                    _loginView.showError("登录组件初始化失败，请重新打开应用。");
                }
                return;
            }
            if (_loginManager != null)
            {
                for each (var eventName:String in LOGIN_EVENT_NAMES)
                {
                    try
                    {
                        _loginManager["addEventListener"](eventName, onLoginFlowEvent);
                    }
                    catch (ae:Error)
                    {
                        AppLog.log("listen " + eventName + " failed");
                    }
                }
            }
            else
            {
                AppLog.log("LoginManager class not found in any domain");
            }
            hideNativeViews();
            AppLog.log("login component ready; manager=" + (_loginManager != null));
            if (_loginView != null)
            {
                _loginView.setReady(true, "游戏组件已就绪，请输入米米号登录");
            }
            stopPreLoginWatch();
            if (_preLoginNoticeActive || _loadNoticeShown)
            {
                _preLoginNoticeActive = false;
                hideLoadNotice();
            }
        }

        private function hideNativeViews():void
        {
            if (_loginContent == null)
            {
                return;
            }
            var methods:Array = ["hideFirstPage", "hideLocalView", "hideLoginView"];
            for each (var name:String in methods)
            {
                try
                {
                    var fn:* = _loginContent[name];
                    if (fn != null)
                    {
                        fn();
                    }
                }
                catch (e:Error)
                {
                }
            }
        }

        private function removeLoginListeners():void
        {
            if (_loginManager == null)
            {
                return;
            }
            for each (var eventName:String in LOGIN_EVENT_NAMES)
            {
                try
                {
                    _loginManager["removeEventListener"](eventName, onLoginFlowEvent);
                }
                catch (e:Error)
                {
                }
            }
            _loginManager = null;
        }

        // ------------------------------------------------------------------ //
        // 米米号认证（HTTPS），不使用任何第三方服务器
        // ------------------------------------------------------------------ //
        private function onLoginSubmit(account:String, password:String, remember:Boolean):void
        {
            if (_busy || _entering)
            {
                return;
            }
            if (_loginContent == null || _loginManager == null)
            {
                if (_loginView != null)
                {
                    _loginView.showError("登录组件尚未就绪，请稍候再试。");
                }
                return;
            }
            var cleanAccount:String = account.replace(/^\s+|\s+$/g, "");
            if (!/^[0-9]{5,10}$/.test(cleanAccount))
            {
                _loginView.showError("请输入正确的米米号（5-10 位数字）");
                return;
            }
            var numericUid:Number = Number(cleanAccount);
            if (numericUid <= 0 || numericUid > 4294967295)
            {
                _loginView.showError("米米号格式异常，请检查后重试。");
                return;
            }
            _busy = true;
            _entering = false;
            _serverSubmitted = false;
            stopServerDispatch();
            _pendingServer = null;
            stopRetryTimer();
            _sessionHex = "";
            _entryRetryCount = 0;
            _pendingAccount = cleanAccount;
            if (_loginView != null)
            {
                _loginView.showBusy("正在验证米米号…");
            }
            AppLog.log("auth request started");

            var hash:String = MD5.hash(password);
            var stamp:Number = new Date().getTime();
            var url:String = "https://account-co.61.com/index.php?r=userIdentity/authenticate&callback=cb" +
                "&account=" + encodeURIComponent(cleanAccount) +
                "&rememberAcc=false&passwd=" + hash +
                "&rememberPwd=true&game=02&tad=none&_=" + stamp;
            var request:URLRequest = new URLRequest(url);
            request.method = URLRequestMethod.GET;
            try
            {
                request.userAgent = "Mozilla/5.0 (Linux; Android 10; Aseer) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36";
            }
            catch (ua:Error)
            {
            }
            try
            {
                request.requestHeaders = [new URLRequestHeader("Referer", "https://account.61.com/")];
            }
            catch (he:Error)
            {
            }

            _authLoader = new URLLoader();
            _authLoader.dataFormat = URLLoaderDataFormat.TEXT;
            _authLoader.addEventListener(Event.COMPLETE, onAuthComplete);
            _authLoader.addEventListener(IOErrorEvent.IO_ERROR, onAuthError);
            _authLoader.addEventListener(SecurityErrorEvent.SECURITY_ERROR, onAuthError);
            _authTimer = new Timer(15000, 1);
            _authTimer.addEventListener(TimerEvent.TIMER, onAuthTimeout);
            _authTimer.start();
            try
            {
                _authLoader.load(request);
            }
            catch (le:Error)
            {
                AppLog.log("auth load call failed: " + le.name);
                _failLogin("无法发起登录请求，请检查网络后重试。");
            }
        }

        private function onAuthComplete(e:Event):void
        {
            var loader:URLLoader = e.target as URLLoader;
            if (loader == null || loader != _authLoader)
            {
                return;
            }
            var raw:String = "";
            try
            {
                raw = String(loader.data);
            }
            catch (de:Error)
            {
                raw = "";
            }
            cleanupAuth();

            var jsonText:String = extractJson(raw);
            if (jsonText == null)
            {
                AppLog.log("auth response was not JSONP");
                _failLogin("登录服务返回格式异常，请稍后重试。");
                return;
            }
            var obj:Object = null;
            try
            {
                obj = JSON.parse(jsonText);
            }
            catch (pe:Error)
            {
                obj = null;
            }
            if (obj == null)
            {
                AppLog.log("auth JSON parse failed");
                _failLogin("登录服务返回数据异常，请稍后重试。");
                return;
            }

            var result:int = int(obj["result"]);
            AppLog.log("auth response result=" + result);
            if (result != 0)
            {
                var err:String = obj["err_desc"] == null ? "" : String(obj["err_desc"]);
                err = cleanMessage(err);
                if (err == "")
                {
                    err = "米米号或密码不正确，请检查后重试。";
                }
                _failLogin(err);
                return;
            }
            var session:String = "";
            try
            {
                if (obj["session"] != null)
                {
                    session = String(obj["session"]);
                }
                else if (obj["data"] != null && obj["data"]["session"] != null)
                {
                    session = String(obj["data"]["session"]);
                }
            }
            catch (se:Error)
            {
                session = "";
            }
            var sessionHex:String = session.replace(/^\s+|\s+$/g, "").toLowerCase();
            if (sessionHex == "" || sessionHex.length % 2 != 0 || sessionHex.length > 32 ||
                !/^[0-9a-f]+$/.test(sessionHex))
            {
                AppLog.log("auth session malformed len=" + sessionHex.length);
                _failLogin("登录返回的会话格式异常，请稍后重试。");
                return;
            }
            while (sessionHex.length < 32)
            {
                sessionHex = "0" + sessionHex;
            }
            if (_loginContent == null)
            {
                _failLogin("登录组件已关闭，请重新打开应用。");
                return;
            }
            AppLog.log("auth ok; injecting session into official login module");
            hideNativeViews();
            _sessionHex = sessionHex;
            _entryRetryCount = 0;
            _entering = true;
            _busy = true;
            _lastUid = uint(Number(_pendingAccount));
            if (_loginView != null)
            {
                _loginView.showBusy("正在连接游戏服务器…");
            }
            var uidHex:String = _lastUid.toString(16);
            while (uidHex.length < 8)
            {
                uidHex = "0" + uidHex;
            }
            try
            {
                _loginContent["startWebSessionLogin"](uidHex + sessionHex);
            }
            catch (ie:Error)
            {
                AppLog.log("startWebSessionLogin call failed: " + ie.name);
                _failLogin("进入游戏失败，请稍后重试。");
                return;
            }
            startEntryTimer(45000);
        }

        private function onAuthError(e:Event):void
        {
            var loader:URLLoader = e.target as URLLoader;
            if (loader == null || loader != _authLoader)
            {
                return;
            }
            AppLog.log("auth network error: " + e.type);
            _failLogin("网络请求失败，请检查手机网络后重试。");
        }

        private function onAuthTimeout(e:TimerEvent):void
        {
            AppLog.log("auth request timeout");
            _failLogin("验证超时，请检查网络后重试。");
        }

        private function cleanupAuth():void
        {
            stopServerDispatch();
            _pendingServer = null;
            if (_authTimer != null)
            {
                _authTimer.stop();
                _authTimer.removeEventListener(TimerEvent.TIMER, onAuthTimeout);
                _authTimer = null;
            }
            if (_authLoader != null)
            {
                var loader:URLLoader = _authLoader;
                _authLoader = null;
                loader.removeEventListener(Event.COMPLETE, onAuthComplete);
                loader.removeEventListener(IOErrorEvent.IO_ERROR, onAuthError);
                loader.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, onAuthError);
                try
                {
                    loader.close();
                }
                catch (ce:Error)
                {
                }
            }
        }

        private function extractJson(raw:String):String
        {
            if (raw == null)
            {
                return null;
            }
            var text:String = raw.replace(/^\s+|\s+$/g, "");
            if (text.charAt(0) == "{")
            {
                return text;
            }
            var left:int = text.indexOf("(");
            var right:int = text.lastIndexOf(")");
            if (left >= 0 && right > left)
            {
                return text.substring(left + 1, right);
            }
            return null;
        }

        private function cleanMessage(message:String):String
        {
            var text:String = message.replace(/<[^>]*>/g, "");
            text = text.replace(/^\s+|\s+$/g, "");
            if (text.length > 80)
            {
                text = text.substr(0, 80);
            }
            return text;
        }

        private function startEntryTimer(ms:int):void
        {
            stopEntryTimer();
            _entryTimer = new Timer(ms, 1);
            _entryTimer.addEventListener(TimerEvent.TIMER, onEntryTimeout);
            _entryTimer.start();
            _serverSubmittedAt = getTimer();
        }

        private function stopEntryTimer():void
        {
            if (_entryTimer != null)
            {
                _entryTimer.stop();
                _entryTimer.removeEventListener(TimerEvent.TIMER, onEntryTimeout);
                _entryTimer = null;
            }
        }

        private function onEntryTimeout(e:TimerEvent):void
        {
            if (!_busy || _loginView == null)
            {
                stopEntryTimer();
                return;
            }
            AppLog.log("game entry timeout");
            _failLogin(_serverSubmitted ? "进入游戏超时，请检查网络后重试。" : "连接游戏服务器超时，请检查网络后重试。");
        }

        private function _failLogin(message:String):void
        {
            stopEntryTimer();
            stopRetryTimer();
            cleanupAuth();
            _busy = false;
            _entering = false;
            _serverSubmitted = false;
            _pendingAccount = "";
            _sessionHex = "";
            _entryRetryCount = 0;
            if (_loginView != null)
            {
                _loginView.showError(message);
            }
            AppLog.log("login failed");
        }

        // ------------------------------------------------------------------ //
        // 官方登录事件：自动选服、错误提示
        // ------------------------------------------------------------------ //
        private function onLoginFlowEvent(e:Event):void
        {
            var type:String = e.type;
            if (type == "show_server_list" || type == "show_all_server_list")
            {
                if (!_entering || _serverSubmitted)
                {
                    return;
                }
                var list:Array = null;
                try
                {
                    list = e["obj"] as Array;
                }
                catch (ae:Error)
                {
                    list = null;
                }
                var server:Object = pickServer(list);
                if (server == null)
                {
                    _failLogin("没有可用服务器，请稍后再试。");
                    return;
                }
                if (_loginEventClass == null)
                {
                    _failLogin("登录组件缺少服务器事件类，请重新打开应用。");
                    return;
                }
                _serverSubmitted = true;
                _pendingServer = server;
                if (_loginView != null)
                {
                    _loginView.showBusy("正在进入游戏…");
                }
                AppLog.log("server list ready; auto-entering recommended server");
                stopServerDispatch();
                _serverDispatchTimer = new Timer(250, 1);
                _serverDispatchTimer.addEventListener(TimerEvent.TIMER, onServerDispatchTimer);
                _serverDispatchTimer.start();
                return;
            }
            if (!_entering)
            {
                return;
            }
            if (type == "pwd_faild")
            {
                AppLog.log("login event: pwd_faild");
                _failLogin("米米号或密码校验失败，请重新输入。");
            }
            else if (type == "connect_socket_error")
            {
                AppLog.log("login event: connect_socket_error");
                if (_entryRetryCount < 2 && _sessionHex != "")
                {
                    _entryRetryCount++;
                    _serverSubmitted = false;
                    _pendingServer = null;
                    stopServerDispatch();
                    stopEntryTimer();
                    AppLog.log("switching login server; retry=" + _entryRetryCount);
                    if (_loginView != null)
                    {
                        _loginView.showBusy("登录服务器连接失败，正在切换线路重试…");
                    }
                    stopRetryTimer();
                    _retryTimer = new Timer(800, 1);
                    _retryTimer.addEventListener(TimerEvent.TIMER, onRetrySessionTimer);
                    _retryTimer.start();
                    return;
                }
                _failLogin("连接登录服务器失败，请检查网络后重试。");
            }
            else if (type == "special_alarm")
            {
                AppLog.log("login event: special_alarm");
                _failLogin("账号状态异常，暂时无法进入游戏。");
            }
        }

        private function pickServer(list:Array):Object
        {
            if (list == null)
            {
                return null;
            }
            var best:Object = null;
            for each (var item:Object in list)
            {
                if (item == null)
                {
                    continue;
                }
                var onlineId:uint = 0;
                try
                {
                    onlineId = uint(item["OnlineID"]);
                }
                catch (e:Error)
                {
                    onlineId = 0;
                }
                if (onlineId == 0)
                {
                    continue;
                }
                if (best == null)
                {
                    best = item;
                    continue;
                }
                var friends:Number = 0;
                var bestFriends:Number = 0;
                var users:Number = 0;
                var bestUsers:Number = 0;
                try
                {
                    friends = Number(item["Friends"]);
                    bestFriends = Number(best["Friends"]);
                    users = Number(item["UserCnt"]);
                    bestUsers = Number(best["UserCnt"]);
                }
                catch (ce:Error)
                {
                }
                if (friends > bestFriends || (friends == bestFriends && users < bestUsers))
                {
                    best = item;
                }
            }
            return best;
        }

        private function stopServerDispatch():void
        {
            if (_serverDispatchTimer != null)
            {
                _serverDispatchTimer.stop();
                _serverDispatchTimer.removeEventListener(TimerEvent.TIMER, onServerDispatchTimer);
                _serverDispatchTimer = null;
            }
        }

        private function stopRetryTimer():void
        {
            if (_retryTimer != null)
            {
                _retryTimer.stop();
                _retryTimer.removeEventListener(TimerEvent.TIMER, onRetrySessionTimer);
                _retryTimer = null;
            }
        }

        private function onRetrySessionTimer(e:TimerEvent):void
        {
            stopRetryTimer();
            if (!_entering || !_busy || _loginContent == null || _sessionHex == "")
            {
                return;
            }
            _serverSubmitted = false;
            _pendingServer = null;
            stopServerDispatch();
            stopEntryTimer();
            try
            {
                // 清空上次选中的登录节点，让官方登录组件重新随机选择线路。
                _loginManager["ip"] = "";
                _loginManager["port"] = 0;
            }
            catch (re:Error)
            {
            }
            if (_loginView != null)
            {
                _loginView.showBusy("正在重新连接登录服务器…");
            }
            var uidHex:String = _lastUid.toString(16);
            while (uidHex.length < 8)
            {
                uidHex = "0" + uidHex;
            }
            try
            {
                _loginContent["startWebSessionLogin"](uidHex + _sessionHex);
            }
            catch (ie:Error)
            {
                AppLog.log("retry startWebSessionLogin failed: " + ie.name);
                _failLogin("进入游戏失败，请稍后重试。");
                return;
            }
            startEntryTimer(45000);
        }

        private function onServerDispatchTimer(e:TimerEvent):void
        {
            stopServerDispatch();
            if (!_entering || !_busy || !_serverSubmitted || _pendingServer == null || _loginManager == null || _loginEventClass == null)
            {
                return;
            }
            var server:Object = _pendingServer;
            _pendingServer = null;
            var ip:String = "";
            var port:uint = 0;
            var serverId:uint = 0;
            try
            {
                ip = String(server["IP"]);
                port = uint(server["Port"]);
                serverId = uint(server["OnlineID"]);
            }
            catch (se:Error)
            {
                _failLogin("进入服务器失败，请稍后重试。");
                return;
            }
            var sessionValue:* = _loginManager["session"];
            var client:Object = _gameLoader != null ? _gameLoader.content : null;
            if (ip == "" || port == 0 || sessionValue == null || client == null || client["onLoginSuccess"] == null)
            {
                _failLogin("进入服务器失败，请稍后重试。");
                return;
            }
            AppLog.log("server selected; invoking official client callback");
            try
            {
                _loginManager["ip"] = ip;
                _loginManager["port"] = port;
            }
            catch (ie:Error)
            {
            }
            // 与官方 Login.onEnterHandler 等价：把服务器地址和登录会话交给官方 Client。
            // 直接调用可避开移动端原生服务器列表事件链中的空引用。
            var loginInfo:Object = null;
            try
            {
                var soInfo:Object = _loginManager["soUserInfo"];
                if (soInfo != null)
                {
                    var otherClass:Object = classInAnyDomain("com.robot.login.manager.OtherLoginManager");
                    var otherInstance:Object = otherClass != null ? otherClass["instance"] : null;
                    loginInfo = {
                        "userID": soInfo["userID"],
                        "customID": soInfo["customID"],
                        "lastUsedID": soInfo["lastUsedID"],
                        "loginType": otherInstance != null ? int(otherInstance["type"]) + 1 : 1,
                        "visitType": _loginManager["visit_type"],
                        "loginDevice": _loginManager["use_device"],
                        "channelId": _loginManager["getchannel_id"]()
                    };
                }
            }
            catch (le:Error)
            {
                loginInfo = null;
            }
            try
            {
                client["onLoginSuccess"](ip, port, _lastUid, sessionValue, _loginManager["friendData"],
                                         Boolean(_loginManager["isSeveID"]), "", serverId,
                                         Boolean(_loginManager["isNewSeer"]), _loginManager["dangerLogin"], loginInfo);
            }
            catch (ce:Error)
            {
                var cbDetail:String = ce.name + " id=" + ce.errorID + " msg=" + ce.message;
                try
                {
                    cbDetail += " stack=" + ce.getStackTrace();
                }
                catch (stackErr:Error)
                {
                }
                AppLog.log("official client success callback failed: " + cbDetail);
                _failLogin("进入游戏失败，请稍后重试。");
                return;
            }
            AppLog.log("official client callback returned; loading remaining dlls");
            startEntryTimer(60000);
        }

        // ------------------------------------------------------------------ //
        // 登录成功 → 等官方游戏就绪
        // ------------------------------------------------------------------ //
        private function onGameLoginSuccess():void
        {
            if (_loginView == null)
            {
                return;
            }
            stopEntryTimer();
            cleanupAuth();
            removeLoginListeners();
            if (_loginPoll != null)
            {
                _loginPoll.stop();
                _loginPoll.removeEventListener(TimerEvent.TIMER, onLoginPoll);
                _loginPoll = null;
            }
            _loginContent = null;
            _loginFound = false;
            _busy = false;
            _entering = false;
            _serverSubmitted = false;
            _pendingAccount = "";
            stopRetryTimer();
            _sessionHex = "";
            _entryRetryCount = 0;
            _loggedIn = true;
            _preLoginNoticeActive = false;
            hideLoadNotice();
            _restartingForLoad = false;

            try
            {
                _loginView.clearPassword();
            }
            catch (e:Error)
            {
            }
            var old:LoginView = _loginView;
            _loginView = null;
            if (old.parent != null)
            {
                old.parent.removeChild(old);
            }

            try
            {
                stage.autoOrients = true;
                stage.setAspectRatio("landscape");
            }
            catch (oe:Error)
            {
            }
            ensureGameViewport();
            AppLog.log("session login accepted; game loading; stage=" + stage.stageWidth + "x" + stage.stageHeight +
                       " rootScale=" + Math.round(root.scaleX * 100) / 100);
            startGameWatch();
            startFontSweep();
        }

        private function installClientTrace():void
        {
            try
            {
                var content:Object = _gameLoader != null ? _gameLoader.content : null;
                if (content != null && content["setTraceCallback"] != null)
                {
                    content["setTraceCallback"](function(message:String):void
                    {
                        var line:String = message == null ? "" : message.replace(/[\r\n\t]+/g, " ");
                        if (line.length > 400)
                        {
                            line = line.substr(0, 400) + "…";
                        }
                        AppLog.log("client loader: " + line);
                    });
                    AppLog.log("client loader trace attached; phase=" + readClientString("aseerPhase"));
                }
            }
            catch (traceErr:Error)
            {
                AppLog.log("client loader trace attach failed: " + traceErr.message);
            }
        }

        private function readClientString(key:String):String
        {
            try
            {
                if (_gameLoader != null && _gameLoader.content != null)
                {
                    var value:* = _gameLoader.content[key];
                    if (value != null)
                    {
                        return String(value);
                    }
                }
            }
            catch (e:Error)
            {
            }
            return "";
        }

        private function readClientInt(key:String):int
        {
            try
            {
                if (_gameLoader != null && _gameLoader.content != null)
                {
                    var value:* = _gameLoader.content[key];
                    if (value != null)
                    {
                        return int(value);
                    }
                }
            }
            catch (e:Error)
            {
            }
            return 0;
        }

        private function showLoadNotice(phase:String, clientError:String, elapsed:int):void
        {
            if (stage == null)
            {
                return;
            }
            if (_loadNotice == null)
            {
                _loadNotice = new LoadRecoveryNotice();
                _loadNotice.onRetry = onLoadNoticeRetry;
            }
            var retry:int = readClientInt("aseerRetryCount");
            var failed:Boolean = clientError != "";
            var retryActive:Boolean = phase.indexOf("dll-retry-") == 0;
            var status:String = failed ? "游戏加载遇到问题" :
                                (retryActive ? "网络不稳定，正在重试加载…" : "游戏加载时间较长，正在继续等待…");
            var detail:String = loadNoticeDetail(phase, clientError, retry, elapsed);
            if (!_loadNoticeShown || _loadNotice.parent == null)
            {
                _loadNotice.show(stage, status, detail);
                _loadNoticeShown = true;
                _noticePhase = phase;
                _noticeError = clientError;
                AppLog.log("load recovery notice shown; phase=" + phase +
                           " error=" + clientError + " retry=" + retry);
                return;
            }
            if (phase != _noticePhase || clientError != _noticeError)
            {
                _loadNotice.update(status, detail);
                _noticePhase = phase;
                _noticeError = clientError;
            }
            _loadNotice.bringToFront();
        }

        private function hideLoadNotice():void
        {
            if (_loadNoticeShown)
            {
                AppLog.log("load recovery notice hidden");
            }
            _loadNoticeShown = false;
            _noticePhase = "";
            _noticeError = "";
            if (_loadNotice != null)
            {
                _loadNotice.hide();
            }
        }

        private function loadNoticeDetail(phase:String, clientError:String, retry:int, elapsed:int):String
        {
            if (clientError == "dll-load-failed")
            {
                return "游戏运行模块加载失败，请检查网络后重新进入。";
            }
            if (clientError == "main-setup-failed")
            {
                return "游戏初始化失败，请重新进入。";
            }
            if (clientError == "server-name-load-failed")
            {
                return "服务器配置读取失败，请检查网络后重新进入。";
            }
            if (clientError.indexOf("login-") == 0)
            {
                return "登录组件加载异常，请重新进入。";
            }
            if (clientError != "")
            {
                return "加载失败，请检查网络后重新进入。";
            }
            if (phase.indexOf("dll-retry-") == 0)
            {
                return "网络不稳定，正在重试下载运行模块（" + retry + "/2）。";
            }
            if (phase == "config-load" || phase == "config-loaded" ||
                phase == "version-load" || phase == "version-loaded" ||
                phase == "assets-loaded" || phase == "server-xml-loaded" ||
                phase == "word-xml-loaded" || phase == "dll-xml-loaded" ||
                phase == "server-name-loaded")
            {
                return "当前阶段：正在读取游戏配置…";
            }
            if (phase == "dll-preload" || phase == "dll-loading")
            {
                return "当前阶段：正在加载运行模块…";
            }
            if (phase == "login-component-loading" || phase == "login-loading" ||
                phase == "login-downloaded" || phase == "login-ready")
            {
                return "当前阶段：正在加载登录组件…";
            }
            if (phase == "main-entry-setup")
            {
                return "当前阶段：正在初始化游戏世界…";
            }
            if (phase == "main-entry-returned")
            {
                return "当前阶段：正在同步角色数据…";
            }
            if (elapsed > 600000)
            {
                return "已等待超过 10 分钟，可点击右侧重新进入。";
            }
            return "当前阶段：正在加载游戏…";
        }

        private function onLoadNoticeRetry():void
        {
            if (_restartingForLoad)
            {
                return;
            }
            _restartingForLoad = true;
            AppLog.log("load recovery retry requested");
            if (_loadNotice != null)
            {
                _loadNotice.update("正在重新进入…", "保留本机记住的账号和密码");
            }
            var ok:Boolean = restartApplication();
            if (!ok)
            {
                _restartingForLoad = false;
                AppLog.log("load recovery restart failed");
                if (_loadNotice != null)
                {
                    _loadNotice.update("无法自动重启", "请手动关闭应用后重新打开");
                }
            }
        }

        /**
         * 官方标准对战模块（PetFightDLL_201308.swf）原本在战斗触发时由 FightdllLoader 加载；
         * 该加载器在 AIR 下既没有设置 allowCodeImport，使用相对 URL 时也会落到 app:/。
         * 因此复用已经修补过的 net.DLLLoader 在主游戏后台预加载，避免进入战斗时卡住。
         */
        private function preloadBattleDll():void
        {
            if (_battleDllLoader != null)
            {
                return;
            }
            var loaderClass:* = classInAnyDomain("net.DLLLoader");
            if (loaderClass == null)
            {
                AppLog.log("battle dll loader unavailable");
                return;
            }
            try
            {
                var loader:* = new loaderClass();
                var xml:XML = <Dll><item name="对战系统" path="https://seer.61.com/dll/PetFightDLL_201308.swf"/></Dll>;
                _battleDllLoader = loader;
                loader.addEventListener("complete", onBattleDllComplete);
                loader.addEventListener("ioError", onBattleDllError);
                loader.doLoad(xml, true);
                AppLog.log("battle dll preload started");
            }
            catch (e:Error)
            {
                _battleDllLoader = null;
                AppLog.log("battle dll preload start failed: " + e.name);
            }
        }

        private function onBattleDllComplete(e:Event):void
        {
            var loaded:Boolean = false;
            try
            {
                loaded = ApplicationDomain.currentDomain.hasDefinition("PetFightDLL_201308");
            }
            catch (ce:Error)
            {
                loaded = false;
            }
            AppLog.log("battle dll preload complete; class=" + loaded);
        }

        private function onBattleDllError(e:Event):void
        {
            if (_battleDllLoader != null)
            {
                try
                {
                    _battleDllLoader["removeEventListener"]("complete", onBattleDllComplete);
                    _battleDllLoader["removeEventListener"]("ioError", onBattleDllError);
                }
                catch (ee:Error)
                {
                }
            }
            _battleDllLoader = null;
            AppLog.log("battle dll preload error");
            if (_battleDllRetry < 2)
            {
                _battleDllRetry++;
                if (_battleDllRetryTimer != null)
                {
                    _battleDllRetryTimer.stop();
                    _battleDllRetryTimer.removeEventListener(TimerEvent.TIMER, onBattleDllRetryTimer);
                }
                _battleDllRetryTimer = new Timer(2000, 1);
                _battleDllRetryTimer.addEventListener(TimerEvent.TIMER, onBattleDllRetryTimer);
                _battleDllRetryTimer.start();
            }
        }

        private function onBattleDllRetryTimer(e:TimerEvent):void
        {
            if (_battleDllRetryTimer != null)
            {
                _battleDllRetryTimer.stop();
                _battleDllRetryTimer.removeEventListener(TimerEvent.TIMER, onBattleDllRetryTimer);
                _battleDllRetryTimer = null;
            }
            preloadBattleDll();
        }

        /**
         * 登录组件出现之前也可能停住：版本/资源/服务器配置下载失败或网络假死时，
         * 用户还停在 App 自己的登录页，只看到“正在加载游戏内核…”。
         * 这里在客户端启动后独立观察阶段，超过 30 秒或出现明确错误就显示可见的
         * 恢复提示；75 秒仍无进展时最多自动重启一次（10 分钟内不重复自动重启）。
         */
        private function startPreLoginWatch():void
        {
            if (_preLoginWatch != null || _loggedIn)
            {
                return;
            }
            _preLoginStarted = getTimer();
            _preLoginLastProgress = _preLoginStarted;
            _preLoginProgress = readClientInt("aseerProgress");
            _preLoginWatch = new Timer(1000);
            _preLoginWatch.addEventListener(TimerEvent.TIMER, onPreLoginWatch);
            _preLoginWatch.start();
        }

        private function stopPreLoginWatch():void
        {
            if (_preLoginWatch != null)
            {
                _preLoginWatch.stop();
                _preLoginWatch.removeEventListener(TimerEvent.TIMER, onPreLoginWatch);
                _preLoginWatch = null;
            }
        }

        private function onPreLoginWatch(e:TimerEvent):void
        {
            if (_loginFound || _loggedIn)
            {
                if (_preLoginNoticeActive)
                {
                    _preLoginNoticeActive = false;
                    hideLoadNotice();
                }
                stopPreLoginWatch();
                return;
            }
            if (_restartingForLoad || _loginView == null)
            {
                return;
            }
            var now:int = getTimer();
            var elapsed:int = now - _preLoginStarted;
            var progress:int = readClientInt("aseerProgress");
            if (progress != _preLoginProgress)
            {
                _preLoginProgress = progress;
                _preLoginLastProgress = now;
            }
            var phase:String = readClientString("aseerPhase");
            var clientError:String = readClientString("aseerError");
            if (clientError != "" || elapsed >= 30000)
            {
                showLoadNotice(phase, clientError, elapsed);
                _preLoginNoticeActive = true;
            }
            if (!_preLoginAutoRestartAttempted && now - _preLoginLastProgress >= 75000 &&
                (_preLoginNoticeActive || clientError != ""))
            {
                if (claimPreLoginAutoRestart())
                {
                    _preLoginAutoRestartAttempted = true;
                    AppLog.log("pre-login auto restart requested; phase=" + phase +
                               " error=" + clientError);
                    onLoadNoticeRetry();
                }
            }
        }

        private function claimPreLoginAutoRestart():Boolean
        {
            try
            {
                var store:SharedObject = SharedObject.getLocal("AseerLoginRecovery");
                var now:Number = new Date().time;
                var last:Number = store.data["lastAutoRestart"] == null ?
                    0 : Number(store.data["lastAutoRestart"]);
                if (last > 0 && now - last < 600000)
                {
                    return false;
                }
                store.data["lastAutoRestart"] = now;
                store.flush();
                return true;
            }
            catch (e:Error)
            {
                return false;
            }
        }

        private function startGameWatch():void
        {
            if (_gameWatch != null)
            {
                _gameWatch.stop();
            }
            _gameWatchStarted = getTimer();
            _gameWatch = new Timer(500);
            _gameWatch.addEventListener(TimerEvent.TIMER, onGameWatch);
            _gameWatch.start();
        }

        private function onGameWatch(e:TimerEvent):void
        {
            if (_gameReady || _readyHandled)
            {
                return;
            }
            var now:int = getTimer();
            var elapsed:int = now - _gameWatchStarted;
            if (!_restartingForLoad)
            {
                var phase:String = readClientString("aseerPhase");
                var clientError:String = readClientString("aseerError");
                var retryPhase:Boolean = phase.indexOf("dll-retry-") == 0;
                if (clientError != "" || retryPhase || elapsed >= _loadNoticeMs || _loadNoticeShown)
                {
                    showLoadNotice(phase, clientError, elapsed);
                }
            }
            var mm:Object = gameClass("com.robot.core.manager.MainManager");
            if (mm == null)
            {
                return;
            }
            var actorInfo:Object = null;
            var uid:uint = 0;
            try
            {
                actorInfo = mm["actorInfo"];
                uid = uint(mm["actorID"]);
            }
            catch (ae:Error)
            {
            }
            if (uid == 0 && actorInfo != null)
            {
                try
                {
                    uid = uint(actorInfo["userID"]);
                }
                catch (ue:Error)
                {
                }
            }
            if (uid == 0 || (_lastUid != 0 && uid != _lastUid))
            {
                return;
            }
            var lm:Object = gameClass("com.robot.core.manager.LevelManager");
            if (lm == null)
            {
                return;
            }
            try
            {
                if (lm["appLevel"] == null)
                {
                    return;
                }
                if (mm["actorModel"] == null)
                {
                    return;
                }
            }
            catch (le:Error)
            {
                return;
            }
            onGameReady();
        }

        private function onGameReady():void
        {
            if (_gameReady)
            {
                return;
            }
            _gameReady = true;
            _readyHandled = true;
            hideLoadNotice();
            if (_gameWatch != null)
            {
                _gameWatch.stop();
                _gameWatch.removeEventListener(TimerEvent.TIMER, onGameWatch);
                _gameWatch = null;
            }
            AppLog.log("game ready; installing features");
            ensureGameViewport();
            installResProxy();
            if (_virtualKeyboard == null)
            {
                _virtualKeyboard = new VirtualKeyboard();
                _virtualKeyboard.onVisibilityChange = onVirtualKeyboardVisibility;
                _virtualKeyboard.targetProvider = virtualKeyboardTarget;
                addChild(_virtualKeyboard);
            }
            if (_featureMenu == null)
            {
                _featureMenu = new FeatureMenu(_settings);
                _featureMenu.onToggle = onFeatureToggle;
                _featureMenu.onSpeed = onFeatureSpeed;
                _featureMenu.onJump = onFeatureJump;
                _featureMenu.onMove = onFeatureMove;
                _featureMenu.onRefresh = onFeatureRefresh;
                _featureMenu.onKeyboard = onFeatureKeyboard;
                _featureMenu.onMenuClose = onFeatureMenuClosed;
                addChild(_featureMenu);
            }
            try
            {
                stage.addEventListener(FocusEvent.FOCUS_IN, onStageFocusIn, true);
            }
            catch (focusErr:Error)
            {
            }
            applyHideUsers();
            applySpeed();
            if (_speedTimer == null)
            {
                _speedTimer = new Timer(1200);
                _speedTimer.addEventListener(TimerEvent.TIMER, onSpeedTick);
                _speedTimer.start();
            }
            if (_autoTimer == null)
            {
                _autoTimer = new Timer(700);
                _autoTimer.addEventListener(TimerEvent.TIMER, onAutoTick);
                _autoTimer.start();
            }
            if (_reapplyHideTimer == null)
            {
                _reapplyHideTimer = new Timer(2500, 1);
                _reapplyHideTimer.addEventListener(TimerEvent.TIMER, onReapplyHide);
                _reapplyHideTimer.start();
            }
            AppLog.log("features installed; speed=" + _settings["speed"] + " hideUsers=" + _settings["hideUsers"]);
            if (_battleGuard == null)
            {
                _battleGuard = new BattleAnimationGuard(classInAnyDomain);
                _battleGuard.start();
                AppLog.log("battle animation guard started");
            }
            preloadBattleDll();
            ensureToolbarHoverAdapt();
            ensureTopHudInput();
            installGuideClickGuard();
            _lastSpeedMapId = -1;
            _lastSpeedInFight = false;
        }

        /**
         * 游戏会在最上层挂出“新版主界面引导”（guideMovie，4 页）。
         * 这个 SWF 在部分 Android AIR 环境里会截获全部触摸，却不把
         * MouseEvent.CLICK 派发到 Stage，导致引导本身和下面的活动入口都点不动。
         * 因此由应用把引导层设为不参与原生命中测试，并在捕获阶段把点击
         * 转交给引导自己的 CLICK 处理函数；是否继续、是否在第 4 页勾选
         * “不再提示”仍完全由游戏决定，不跳过引导。
         */
        private function installGuideClickGuard():void
        {
            if (stage == null)
            {
                return;
            }
            if (_guideInputTimer == null)
            {
                try
                {
                    stage.addEventListener(MouseEvent.CLICK, onStageClickForGuide, true);
                }
                catch (e:Error)
                {
                    AppLog.log("icon guide input guard failed: " + e.message);
                    return;
                }
                _guideInputTimer = new Timer(250);
                _guideInputTimer.addEventListener(TimerEvent.TIMER, onGuideInputTick);
                _guideInputTimer.start();
                AppLog.log("icon guide input guard installed");
            }
            refreshGuideInputAdapt();
        }

        private function onGuideInputTick(e:TimerEvent):void
        {
            refreshGuideInputAdapt();
        }

        /**
         * 引导自身不接收原生命中，触摸落到下层应用，再由 CLICK 捕获转发。
         * 只处理位于 App 之上、可见且确实监听 CLICK 的 guideMovie。
         */
        private function refreshGuideInputAdapt():void
        {
            if (stage == null)
            {
                return;
            }
            var guide:DisplayObject = findStageGuide();
            if (guide == null || !guide.visible || !guide.hasEventListener(MouseEvent.CLICK) || !isGuideAboveApp(guide))
            {
                _guideInputTarget = null;
                _guideInputDisabled = false;
                return;
            }
            if (guide != _guideInputTarget)
            {
                _guideInputTarget = guide;
                _guideInputDisabled = false;
            }
            var changed:Boolean = false;
            try
            {
                if (InteractiveObject(guide).mouseEnabled)
                {
                    InteractiveObject(guide).mouseEnabled = false;
                    changed = true;
                }
                if (guide is DisplayObjectContainer && DisplayObjectContainer(guide).mouseChildren)
                {
                    DisplayObjectContainer(guide).mouseChildren = false;
                    changed = true;
                }
            }
            catch (e:Error)
            {
                AppLog.log("icon guide input adapt failed: " + e.message);
                return;
            }
            if (changed && !_guideInputDisabled)
            {
                _guideInputDisabled = true;
                AppLog.log("icon guide input adapt; native hit disabled, click forwarding enabled");
            }
        }

        private function isGuideAboveApp(guide:DisplayObject):Boolean
        {
            try
            {
                return stage.getChildIndex(guide) > stage.getChildIndex(this);
            }
            catch (e:Error)
            {
                return false;
            }
        }

        private function onStageClickForGuide(e:MouseEvent):void
        {
            if (_guideClickForwarding || stage == null)
            {
                return;
            }
            var guide:DisplayObject = findStageGuide();
            if (guide == null || !guide.visible || !guide.hasEventListener(MouseEvent.CLICK) || !isGuideAboveApp(guide))
            {
                return;
            }
            var forwardTarget:DisplayObject = guide;
            var checkButton:DisplayObject = null;
            try
            {
                checkButton = guide["checkBtn"] as DisplayObject;
            }
            catch (checkErr:Error)
            {
                checkButton = null;
            }
            if (checkButton != null)
            {
                var b:Rectangle = guideCheckHitArea(guide);
                if (b != null && e.stageX >= b.x && e.stageX <= b.x + b.width &&
                    e.stageY >= b.y && e.stageY <= b.y + b.height)
                {
                    forwardTarget = checkButton;
                }
            }
            _guideClickForwarding = true;
            try
            {
                var local:Point = forwardTarget.globalToLocal(new Point(e.stageX, e.stageY));
                e.stopImmediatePropagation();
                forwardTarget.dispatchEvent(new MouseEvent(MouseEvent.CLICK, true, false, local.x, local.y));
                AppLog.log("icon guide click forwarded; target=" + (forwardTarget == guide ? "guide" : "check"));
            }
            catch (fwdErr:Error)
            {
                AppLog.log("icon guide click forward failed: " + fwdErr.message);
            }
            finally
            {
                _guideClickForwarding = false;
            }
        }

        /**
         * checkBtn 是 SimpleButton，它的 getBounds() 在旧 SWF + 新 AIR 下会
         * 返回无效值（宽高为 0，坐标极大）。改用可见的 check 影片（16×16 的
         * 勾选框）和同层的“不再提示”文本合并出命中区域，再把点击派发给
         * 游戏原本监听的 checkBtn，保留“不再提示”的勾选行为。
         */
        private function guideCheckHitArea(guide:DisplayObject):Rectangle
        {
            try
            {
                var indicator:DisplayObject = guide["check"] as DisplayObject;
                if (indicator == null || !indicator.visible)
                {
                    return null;
                }
                var area:Rectangle = indicator.getBounds(stage);
                if (!this.validGuideRect(area))
                {
                    return null;
                }
                if (guide is DisplayObjectContainer)
                {
                    var children:DisplayObjectContainer = DisplayObjectContainer(guide);
                    for (var i:int = 0; i < children.numChildren; i++)
                    {
                        var child:DisplayObject = children.getChildAt(i);
                        if (child is TextField && String(TextField(child).text).indexOf("不再提示") >= 0)
                        {
                            var labelBounds:Rectangle = child.getBounds(stage);
                            if (this.validGuideRect(labelBounds))
                            {
                                area = area.union(labelBounds);
                            }
                            break;
                        }
                    }
                }
                if (area.width < 40)
                {
                    area.width = 120;
                }
                area.inflate(5, 5);
                return area;
            }
            catch (e:Error)
            {
                return null;
            }
        }

        private function validGuideRect(r:Rectangle):Boolean
        {
            if (r == null || isNaN(r.x) || isNaN(r.y) || isNaN(r.width) || isNaN(r.height))
            {
                return false;
            }
            if (!isFinite(r.x) || !isFinite(r.y) || !isFinite(r.width) || !isFinite(r.height))
            {
                return false;
            }
            return r.width >= 8 && r.height >= 8 && r.width < 300 && r.height < 80 &&
                   r.x > -100 && r.y > -100 && r.x < 1100 && r.y < 700;
        }

        private function findStageGuide():DisplayObject
        {
            if (stage == null)
            {
                return null;
            }
            for (var i:int = stage.numChildren - 1; i >= 0; i--)
            {
                var d:DisplayObject = stage.getChildAt(i);
                if (d == this)
                {
                    continue;
                }
                try
                {
                    var className:String = flash.utils.getQualifiedClassName(d);
                    if (className == "guideMovie" || className.indexOf("::guideMovie") >= 0)
                    {
                        return d;
                    }
                }
                catch (e:Error)
                {
                }
            }
            return null;
        }

        // ------------------------------------------------------------------ //
        // 底部工具栏四项：好友 / 聊天 / 物品 / 精灵的高保真点击适配
        // 第一次点击只模拟鼠标悬停（MOUSE_OVER / ROLL_OVER），第二次才放行真正的点击。
        // 物品和精灵在 PC 上本来就是靠 ROLL_OVER 展开子菜单，第一次点击如果直接当 CLICK
        // 会落在没有监听器的根按钮上，且触摸抬起后 ROLL_OUT 又会把子菜单收起。
        // ------------------------------------------------------------------ //
        private function ensureToolbarHoverAdapt():void
        {
            var ctrl:Object = classInAnyDomain("com.robot.app.toolBar.ToolBarController");
            if (ctrl == null)
            {
                return;
            }
            var panel:Object = null;
            try
            {
                panel = ctrl["panel"];
            }
            catch (e1:Error)
            {
                return;
            }
            if (panel == null)
            {
                return;
            }
            var ui:DisplayObject = null;
            try
            {
                ui = panel["getMainUi"]() as DisplayObject;
            }
            catch (e2:Error)
            {
                return;
            }
            if (ui == null)
            {
                return;
            }
            if (!_toolbarListenerReady)
            {
                try
                {
                    stage.addEventListener(MouseEvent.CLICK, onToolbarClickCapture, true);
                    _toolbarListenerReady = true;
                }
                catch (le:Error)
                {
                }
            }
            if (ui == _toolbarRoot && _toolbarRects != null)
            {
                return;
            }
            var friendBtn:DisplayObject = ui["friendBtn"] as DisplayObject;
            var chatBtn:DisplayObject = ui["showChatBtn"] as DisplayObject;
            var bagBtn:DisplayObject = ui["bagBtn"] as DisplayObject;
            var petBtn:DisplayObject = ui["petBtn"] as DisplayObject;
            if (friendBtn == null || chatBtn == null || bagBtn == null || petBtn == null)
            {
                return;
            }
            // 物品、精灵的根按钮在展开子菜单会停在 frame 2；等收起时再量取基础热区。
            if (!toolbarButtonCollapsed(bagBtn) || !toolbarButtonCollapsed(petBtn))
            {
                return;
            }
            var rects:Object = {};
            rects["friend"] = toolbarButtonRect(friendBtn);
            rects["chat"] = toolbarButtonRect(chatBtn);
            rects["bag"] = toolbarButtonRect(bagBtn);
            rects["pet"] = toolbarButtonRect(petBtn);
            _toolbarRoot = ui;
            _toolbarButtons = {"friend": friendBtn, "chat": chatBtn, "bag": bagBtn, "pet": petBtn};
            _toolbarRects = rects;
            _toolbarHoverId = "";
            AppLog.log("toolbar adapt ready; " + toolbarRectsLog() + " stage=" + stage.stageWidth + "x" + stage.stageHeight + " rootScale=" + Math.round(scaleX * 100) / 100);
        }

        // ------------------------------------------------------------------ //
        // 顶部 HUD：IconController 的图标在部分 AIR 环境中收不到原生点击。
        // 在应用层用透明命中层按图标实际边界转发 CLICK，不改变游戏逻辑。
        // 只在无模块面板、非战斗、iconLevel 可用的状态下启用。
        // ------------------------------------------------------------------ //
        private function ensureTopHudInput():void
        {
            if (_hudHitLayer == null)
            {
                _hudHitLayer = new Sprite();
                _hudHitLayer.name = "zlflashTopHudInput";
                _hudHitLayer.mouseChildren = false;
                _hudHitLayer.mouseEnabled = false;
                _hudHitLayer.addEventListener(MouseEvent.CLICK, onTopHudHitClick);
                addChildAt(_hudHitLayer, numChildren > 1 ? 1 : numChildren);
            }
            if (_hudHitTimer == null)
            {
                _hudHitTimer = new Timer(500);
                _hudHitTimer.addEventListener(TimerEvent.TIMER, onTopHudHitTick);
                _hudHitTimer.start();
            }
            refreshTopHudInput();
        }

        private function onTopHudHitTick(e:TimerEvent):void
        {
            refreshTopHudInput();
        }

        private function refreshTopHudInput():void
        {
            if (_hudHitLayer == null || !_gameReady || !_readyHandled)
            {
                return;
            }
            var active:Boolean = false;
            var nextRects:Array = [];
            var signature:String = "";
            try
            {
                var lm:Object = classInAnyDomain("com.robot.core.manager.LevelManager");
                if (lm == null)
                {
                    return;
                }
                var iconLevel:DisplayObjectContainer = lm["iconLevel"] as DisplayObjectContainer;
                var toolsLevel:DisplayObjectContainer = lm["toolsLevel"] as DisplayObjectContainer;
                var appLevel:DisplayObjectContainer = lm["appLevel"] as DisplayObjectContainer;
                var topLevel:DisplayObjectContainer = lm["topLevel"] as DisplayObjectContainer;
                var gameLevel:DisplayObjectContainer = lm["gameLevel"] as DisplayObjectContainer;
                if (iconLevel == null || toolsLevel == null)
                {
                    return;
                }
                var modules:int = 0;
                try
                {
                    var moduleManager:Object = classInAnyDomain("com.robot.core.manager.ModuleManager");
                    if (moduleManager != null)
                    {
                        modules = int(moduleManager["moduleNum"]);
                    }
                }
                catch (me:Error)
                {
                    modules = 0;
                }
                active = iconLevel.visible && iconLevel.mouseEnabled && iconLevel.mouseChildren &&
                         toolsLevel.mouseEnabled && toolsLevel.mouseChildren &&
                         modules <= 0 &&
                         (appLevel == null || appLevel.numChildren == 0) &&
                         (topLevel == null || topLevel.numChildren == 0) &&
                         (gameLevel == null || gameLevel.numChildren == 0) &&
                         !isInFightNow();
                if (active)
                {
                    var ctrl:Object = classInAnyDomain("com.robot.app2.systems.iconLevel.IconController");
                    var arr:Array = null;
                    if (ctrl != null)
                    {
                        try
                        {
                            arr = ctrl["iconViewArr"] as Array;
                        }
                        catch (ce:Error)
                        {
                            arr = null;
                        }
                    }
                    if (arr != null)
                    {
                        for (var i:int = 0; i < arr.length; i++)
                        {
                            var view:Object = arr[i];
                            var ui:DisplayObject = null;
                            try
                            {
                                ui = view["ui"] as DisplayObject;
                            }
                            catch (ue:Error)
                            {
                            }
                            if (ui == null || !ui.visible)
                            {
                                continue;
                            }
                            var b:Rectangle = ui.getBounds(stage);
                            if (b.width < 4 || b.height < 4 || b.y > 210 || b.y + b.height < 0 ||
                                b.x > 960 || b.x + b.width < 0)
                            {
                                continue;
                            }
                            var target:DisplayObject = topHudClickTarget(view, ui);
                            if (target == null)
                            {
                                continue;
                            }
                            var entry:Object = {
                                "x": b.x - 2,
                                "y": b.y - 2,
                                "w": b.width + 4,
                                "h": b.height + 4,
                                "target": target
                            };
                            nextRects.push(entry);
                            signature += Math.round(b.x) + "," + Math.round(b.y) + "," +
                                         Math.round(b.width) + "," + Math.round(b.height) + ";";
                        }
                    }
                }
            }
            catch (e:Error)
            {
                active = false;
            }
            if (!active || nextRects.length == 0)
            {
                if (_hudHitSignature != "")
                {
                    _hudHitLayer.graphics.clear();
                    _hudHitSignature = "";
                }
                _hudHitRects = [];
                _hudHitLayer.mouseEnabled = false;
                return;
            }
            _hudHitRects = nextRects;
            _hudHitLayer.mouseEnabled = true;
            if (signature != _hudHitSignature)
            {
                _hudHitSignature = signature;
                var g:Graphics = _hudHitLayer.graphics;
                g.clear();
                g.beginFill(0x000000, 0);
                for each (var item:Object in nextRects)
                {
                    g.drawRect(item["x"], item["y"], item["w"], item["h"]);
                }
                g.endFill();
            }
        }

        private function topHudClickTarget(view:Object, ui:DisplayObject):DisplayObject
        {
            try
            {
                if (ui.hasEventListener(MouseEvent.CLICK))
                {
                    return ui;
                }
                var main:DisplayObject = view["_mainIconCon"] as DisplayObject;
                if (main != null && main.hasEventListener(MouseEvent.CLICK))
                {
                    return main;
                }
            }
            catch (e:Error)
            {
            }
            return ui;
        }

        private function onTopHudHitClick(e:MouseEvent):void
        {
            var hit:Object = null;
            for each (var item:Object in _hudHitRects)
            {
                if (e.stageX >= item["x"] && e.stageX <= item["x"] + item["w"] &&
                    e.stageY >= item["y"] && e.stageY <= item["y"] + item["h"])
                {
                    hit = item;
                    break;
                }
            }
            if (hit == null)
            {
                return;
            }
            var target:DisplayObject = hit["target"] as DisplayObject;
            if (target == null || stage == null)
            {
                return;
            }
            try
            {
                var local:Point = target.globalToLocal(new Point(e.stageX, e.stageY));
                target.dispatchEvent(new MouseEvent(MouseEvent.CLICK, true, false, local.x, local.y));
                AppLog.log("top hud click forwarded");
            }
            catch (re:Error)
            {
                AppLog.log("top hud click error " + re.message);
            }
        }

        private function toolbarButtonCollapsed(btn:DisplayObject):Boolean
        {
            var frame:* = null;
            try
            {
                frame = btn["currentFrame"];
            }
            catch (e:Error)
            {
                return true;
            }
            if (frame == null)
            {
                return true;
            }
            return int(frame) <= 1;
        }

        private function toolbarButtonRect(btn:DisplayObject):Rectangle
        {
            var r:Rectangle = btn.getBounds(stage);
            // 给图标四周留一点手指误差。
            r.inflate(3, 3);
            return r;
        }

        private function toolbarRectsLog():String
        {
            var ids:Array = ["friend", "chat", "bag", "pet"];
            var out:String = "";
            for each (var id:String in ids)
            {
                var r:Rectangle = _toolbarRects[id] as Rectangle;
                if (r != null)
                {
                    out += id + "=" + Math.round(r.x) + "," + Math.round(r.y) + "," + Math.round(r.width) + "," + Math.round(r.height) + " ";
                }
            }
            return out;
        }

        private function toolbarHitId(x:Number, y:Number):String
        {
            if (_toolbarRects == null)
            {
                return "";
            }
            var ids:Array = ["friend", "chat", "bag", "pet"];
            for each (var id:String in ids)
            {
                var r:Rectangle = _toolbarRects[id] as Rectangle;
                if (r != null && r.contains(x, y))
                {
                    return id;
                }
            }
            return "";
        }

        private function isToolbarDisplay(t:DisplayObject):Boolean
        {
            var n:int = 0;
            while (t != null && n++ < 96)
            {
                if (t == _toolbarRoot)
                {
                    return true;
                }
                t = t.parent;
            }
            return false;
        }

        private function onToolbarClickCapture(e:MouseEvent):void
        {
            if (_toolbarRoot == null || _toolbarRects == null)
            {
                return;
            }
            if (isInFightNow())
            {
                // 战斗中把输入完全交还给战斗界面，避免任何点击拦截。
                _toolbarHoverId = "";
                return;
            }
            var target:DisplayObject = e.target as DisplayObject;
            if (target == null || !isToolbarDisplay(target))
            {
                _toolbarHoverId = "";
                return;
            }
            var id:String = toolbarHitId(e.stageX, e.stageY);
            if (id == "")
            {
                // 点的是展开后的子菜单（在基础按钮热区之外），正常放行。
                _toolbarHoverId = "";
                return;
            }
            if (_toolbarHoverId == id)
            {
                // 第二次点击：真正执行点击。
                _toolbarHoverId = "";
                if (_toolbarLogs < 30)
                {
                    _toolbarLogs++;
                    AppLog.log("toolbar click #" + _toolbarLogs + ": " + id);
                }
                return;
            }
            // 第一次点击：只悬停，不触发游戏里的 CLICK。
            _toolbarHoverId = id;
            e.stopImmediatePropagation();
            try
            {
                e.preventDefault();
            }
            catch (pe:Error)
            {
            }
            if (_toolbarLogs < 30)
            {
                _toolbarLogs++;
                AppLog.log("toolbar hover #" + _toolbarLogs + ": " + id);
            }
            var btn:DisplayObject = _toolbarButtons[id] as DisplayObject;
            if (btn != null)
            {
                try
                {
                    var local:Point = btn.globalToLocal(new Point(e.stageX, e.stageY));
                    btn.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_OVER, true, false, local.x, local.y));
                    btn.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OVER, false, false, local.x, local.y));
                    btn.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_MOVE, true, false, local.x, local.y));
                }
                catch (he:Error)
                {
                }
            }
        }

        private function onReapplyHide(e:TimerEvent):void
        {
            if (_reapplyHideTimer != null)
            {
                _reapplyHideTimer.stop();
                _reapplyHideTimer.removeEventListener(TimerEvent.TIMER, onReapplyHide);
                _reapplyHideTimer = null;
            }
            if (_gameReady && _readyHandled)
            {
                applyHideUsers();
            }
        }

        // ------------------------------------------------------------------ //
        // 游戏类与资源代理
        // ------------------------------------------------------------------ //
        private function gameClass(name:String):Object
        {
            try
            {
                if (_gameDomain != null && _gameDomain.hasDefinition(name))
                {
                    return _gameDomain.getDefinition(name);
                }
            }
            catch (e:Error)
            {
            }
            try
            {
                if (_gameLoader != null && _gameLoader.content != null &&
                    _gameLoader.content.loaderInfo.applicationDomain.hasDefinition(name))
                {
                    return _gameLoader.content.loaderInfo.applicationDomain.getDefinition(name);
                }
            }
            catch (e2:Error)
            {
            }
            return null;
        }

        private function classInAnyDomain(name:String):Object
        {
            var domains:Array = [_loginDomain, _gameDomain, _clientDomain, ApplicationDomain.currentDomain];
            for each (var domain:ApplicationDomain in domains)
            {
                if (domain == null)
                {
                    continue;
                }
                try
                {
                    if (domain.hasDefinition(name))
                    {
                        return domain.getDefinition(name);
                    }
                }
                catch (e:Error)
                {
                }
            }
            return null;
        }

        private function installResProxy():void
        {
            if (_resProxyInstalled)
            {
                return;
            }
            var vmClass:Object = gameClass("com.robot.core.manager.VersionManager");
            if (_taomeeVmClass == null)
            {
                _taomeeVmClass = classInAnyDomain("com.taomee.plugins.versionManager.TaomeeVersionManager");
            }
            if (vmClass == null || _taomeeVmClass == null)
            {
                AppLog.log("res proxy unavailable; vm=" + (vmClass != null) + " taomee=" + (_taomeeVmClass != null));
                return;
            }
            try
            {
                _taomeeVmInstance = _taomeeVmClass["getInstance"]();
            }
            catch (ie:Error)
            {
                _taomeeVmInstance = null;
            }
            if (_taomeeVmInstance == null)
            {
                AppLog.log("res proxy unavailable; instance null");
                return;
            }
            var self:App = this;
            var base:Object = _taomeeVmInstance;
            var proxy:Object = {
                getInstance: function():Object
                {
                    return {
                        getVerURLByNameSpace: function(path:String, flag:Boolean = false):String
                        {
                            return self.mapResourceURL(path);
                        },
                        lastModifiedDate: base["lastModifiedDate"]
                    };
                }
            };
            try
            {
                vmClass["setup"](proxy);
                _resProxyInstalled = true;
                AppLog.log("resource proxy installed");
            }
            catch (se:Error)
            {
                AppLog.log("resource proxy setup failed: " + se.name);
            }
        }

        private function mapResourceURL(path:String):String
        {
            // 这个 UI 以远程 SWF 加载时，AIR 的跨安全域限制会让其中的动态文本
            // 无法使用 App 已嵌入的中文字体，原生触控也不会进入我们可见的事件链，
            // 表现就是个人信息数值空白、按钮无反应。使用随包本地副本后恢复正常。
            if (path != null && path.indexOf("2015/0619/UserInfoUI") >= 0)
            {
                return "app:/UserInfoUI.swf";
            }
            var url:String = null;
            try
            {
                if (_taomeeVmInstance != null)
                {
                    url = String(_taomeeVmInstance["getVerURLByNameSpace"](path));
                }
            }
            catch (e:Error)
            {
                url = null;
            }
            if (url == null || url == "")
            {
                url = path;
            }
            if (url != null && url != "" &&
                url.indexOf("://") < 0 && url.indexOf("app:/") != 0 &&
                url.indexOf("file:") != 0 && url.indexOf("data:") != 0)
            {
                if (url.substr(0, 2) == "//")
                {
                    url = "https:" + url;
                }
                else
                {
                    while (url.charAt(0) == "/")
                    {
                        url = url.substring(1);
                    }
                    url = "https://seer.61.com/" + url;
                }
            }
            var low:String = path.toLowerCase();
            var hasFightSkill:Boolean = low.indexOf("fightresource/skill/swf/") >= 0 || low.indexOf("groupfightresource/skill/") >= 0;
            var hasFightPet:Boolean = low.indexOf("fightresource/pet/swf/") >= 0;

            if (hasFightSkill)
            {
                if (Boolean(_settings["skillClear"]))
                {
                    var skillCaller:Boolean = isCaller(["AssetsLoadManager/loadSkills", "AssetsLoadManager/errorLoadHandler"]);
                    if (skillCaller)
                    {
                        if (_skillBlankLogs < 4)
                        {
                            _skillBlankLogs++;
                            AppLog.log("skill blank #" + _skillBlankLogs);
                        }
                        return "app:/BlankSkill.swf";
                    }
                }
            }
            else if (hasFightPet && Boolean(_settings["petClear"]))
            {
                var petCaller:Boolean = isCaller(["AssetsLoadManager/loadPets"]);
                if (petCaller)
                {
                    if (_petBlankLogs < 4)
                    {
                        _petBlankLogs++;
                        AppLog.log("pet blank #" + _petBlankLogs);
                    }
                    return "app:/BlankPet.swf";
                }
            }
            return url;
        }

        private function isCaller(markers:Array):Boolean
        {
            var stack:String = null;
            try
            {
                stack = new Error().getStackTrace();
            }
            catch (e:Error)
            {
                stack = null;
            }
            if (stack == null)
            {
                return false;
            }
            for each (var marker:String in markers)
            {
                if (stack.indexOf(marker) >= 0)
                {
                    return true;
                }
            }
            return false;
        }

        // ------------------------------------------------------------------ //
        // 隐藏其他用户 / 变速 / 自动恢复 / 自动确认
        // ------------------------------------------------------------------ //
        private function applyHideUsers():void
        {
            if (!_gameReady)
            {
                return;
            }
            var hide:Boolean = Boolean(_settings["hideUsers"]);
            var um:Object = gameClass("com.robot.core.manager.UserManager");
            var mm:Object = gameClass("com.robot.core.manager.MapManager");
            try
            {
                if (um != null)
                {
                    um["isShow"] = !hide;
                }
            }
            catch (e1:Error)
            {
            }
            try
            {
                if (mm != null)
                {
                    var map:Object = mm["currentMap"];
                    if (map != null)
                    {
                        if (hide)
                        {
                            map["hideAllUser"]();
                        }
                        else
                        {
                            map["showAllUser"]();
                        }
                    }
                }
            }
            catch (e2:Error)
            {
            }
            try
            {
                var tc:Object = gameClass("com.robot.app.toolBar.ToolBarController");
                if (tc != null && tc["showOrHideAllUser"] != null)
                {
                    tc["showOrHideAllUser"](!hide);
                }
            }
            catch (e3:Error)
            {
            }
            if (!_hideLogged)
            {
                _hideLogged = true;
                AppLog.log("hide users applied: " + hide);
            }
        }

        private function isInFightNow():Boolean
        {
            try
            {
                var lm:Object = gameClass("com.robot.core.manager.LevelManager");
                if (lm != null)
                {
                    var fightLevel:DisplayObjectContainer = lm["fightLevel"] as DisplayObjectContainer;
                    return fightLevel != null && fightLevel.numChildren > 0;
                }
            }
            catch (e:Error)
            {
            }
            return false;
        }

        private function currentMapId():int
        {
            try
            {
                var mm:Object = gameClass("com.robot.core.manager.MapManager");
                if (mm != null && mm["currentMap"] != null)
                {
                    return int(mm["currentMap"]["id"]);
                }
            }
            catch (e:Error)
            {
            }
            return -1;
        }

        private function isGameManagedFrameRateMap(mapId:int):Boolean
        {
            // “泡泡”等小游戏的 MapProcess 会自行设置 40 帧，并在结束时恢复 24 帧。
            return mapId == 316 || mapId == 512;
        }

        private function targetFrameRate():int
        {
            var speed:Number = Number(_settings["speed"]);
            if (isNaN(speed) || speed <= 1)
            {
                return 24;
            }
            return Math.min(60, Math.round(24 * speed));
        }

        private function applySpeed():void
        {
            if (!_gameReady)
            {
                return;
            }
            ensureGameViewport();
            applySpeedFrameRate();
            applySpeedModules();
            applyActorSpeed();
            if (!_speedLogged)
            {
                _speedLogged = true;
                AppLog.log("speed applied: " + _settings["speed"] + "x fr=" + stage.frameRate);
            }
        }

        private function applySpeedFrameRate():void
        {
            // 战斗和小游戏会自行暂停/恢复或修改帧率；这里只在非战斗状态主动设置。
            if (isInFightNow() || isGameManagedFrameRateMap(currentMapId()))
            {
                return;
            }
            try
            {
                var target:int = targetFrameRate();
                if (target > 0 && stage.frameRate != target)
                {
                    stage.frameRate = target;
                }
            }
            catch (fe:Error)
            {
            }
        }

        private function applySpeedModules():void
        {
            var speed:Number = Number(_settings["speed"]);
            var fightFrames:int = speed <= 1 ? 30 : Math.min(60, Math.round(24 * speed));
            try
            {
                var fightController:Object = gameClass("com.robot.petFightModule_201308.controller.PetFightController");
                if (fightController != null)
                {
                    fightController["_accelerateFrames"] = fightFrames;
                }
            }
            catch (e1:Error)
            {
                if (!_speedFightWarned)
                {
                    _speedFightWarned = true;
                    AppLog.log("fight speed hook unavailable");
                }
            }
            try
            {
                var timerManager:Object = gameClass("com.robot.petFightModule_201308.view.TimerManager");
                if (timerManager != null)
                {
                    var delay:Number = 2000 / Math.max(1, speed);
                    var autoTimer:* = timerManager["_autoTimer"];
                    if (autoTimer != null && autoTimer.delay != delay)
                    {
                        autoTimer.delay = delay;
                    }
                    var replayTimer:* = timerManager["_replayTimer"];
                    if (replayTimer != null && replayTimer.delay != delay)
                    {
                        replayTimer.delay = delay;
                    }
                }
            }
            catch (e2:Error)
            {
            }
            try
            {
                var mm:Object = gameClass("com.robot.core.manager.MainManager");
                if (mm != null)
                {
                    mm["_interval"] = 0;
                }
            }
            catch (e3:Error)
            {
            }
        }

        private function applyActorSpeed():void
        {
            var speed:Number = Number(_settings["speed"]);
            if (isNaN(speed) || speed <= 0)
            {
                speed = 1;
            }
            try
            {
                var mm:Object = gameClass("com.robot.core.manager.MainManager");
                if (mm == null)
                {
                    return;
                }
                var actor:Object = mm["actorModel"];
                if (actor == null)
                {
                    return;
                }
                var walk:Object = actor["walk"];
                if (walk == null)
                {
                    return;
                }
                var cls:String = flash.utils.getQualifiedClassName(walk);
                if (cls != _speedWalkClass)
                {
                    _speedWalkClass = cls;
                    _speedBase = NaN;
                    _speedFlyBase = NaN;
                }
                if (cls == "com.robot.core.aticon::FlyAction")
                {
                    if (isNaN(_speedFlyBase))
                    {
                        _speedFlyBase = Number(walk["_speed"]);
                    }
                    walk["_speed"] = Math.round(_speedFlyBase * speed * 100) / 100;
                    return;
                }
                if (cls != "com.robot.core.aticon::WalkAction")
                {
                    return;
                }
                var baseSpeed:Number = NaN;
                try
                {
                    var infoClass:Object = gameClass("com.robot.core.config.xml.ItemXMLInfo");
                    var actorInfo:Object = mm["actorInfo"];
                    if (infoClass != null && actorInfo != null)
                    {
                        baseSpeed = Number(infoClass["getSpeed"](actorInfo["clothIDs"]));
                    }
                }
                catch (ie:Error)
                {
                    baseSpeed = NaN;
                }
                if (isNaN(baseSpeed) || baseSpeed <= 0)
                {
                    if (isNaN(_speedBase))
                    {
                        _speedBase = Number(actor["speed"]);
                    }
                    baseSpeed = _speedBase;
                }
                else
                {
                    _speedBase = baseSpeed;
                }
                actor["speed"] = Math.round(baseSpeed * speed * 100) / 100;
            }
            catch (e:Error)
            {
                if (!_speedActorWarned)
                {
                    _speedActorWarned = true;
                    AppLog.log("actor speed hook unavailable: " + e.name);
                }
            }
        }

        private function onSpeedTick(e:TimerEvent):void
        {
            if (!_gameReady)
            {
                return;
            }
            ensureGameViewport();
            ensureToolbarHoverAdapt();
            var inFight:Boolean = isInFightNow();
            var mapId:int = currentMapId();
            var stateChanged:Boolean = (inFight != _lastSpeedInFight) || (mapId != _lastSpeedMapId);
            _lastSpeedInFight = inFight;
            _lastSpeedMapId = mapId;
            if (!inFight)
            {
                if (stateChanged)
                {
                    // 不覆盖战斗自己的 framePause/framePlay，也不覆盖小游戏设置的 40 帧。
                    applySpeedFrameRate();
                }
                if (Number(_settings["speed"]) > 1.001)
                {
                    applySpeedModules();
                    applyActorSpeed();
                }
            }
            if (Boolean(_settings["hideUsers"]))
            {
                _hideRescanCount++;
                if (_hideRescanCount >= 4)
                {
                    _hideRescanCount = 0;
                    applyHideUsers();
                }
            }
        }

        private function onAutoTick(e:TimerEvent):void
        {
            if (!_gameReady)
            {
                return;
            }
            rememberGameFocus();
            if (Boolean(_settings["autoConfirm"]))
            {
                autoConfirmTick();
            }
            autoRecoverTick();
        }

        private function autoConfirmTick():void
        {
            var now:int = getTimer();
            if (now - _lastOkClickAt < 1800)
            {
                return;
            }
            if (now - _lastAutoConfirmScanAt < 1200)
            {
                return;
            }
            _lastAutoConfirmScanAt = now;
            var scanRoot:DisplayObject = _gameLoader != null ? _gameLoader : stage;
            var button:DisplayObject = findVisibleNamed(scanRoot, "okBtn", 0);
            if (button == null)
            {
                return;
            }
            _lastOkClickAt = now;
            _okClicks++;
            if (_okClicks <= 5)
            {
                AppLog.log("auto confirm click #" + _okClicks);
            }
            try
            {
                button.dispatchEvent(new MouseEvent(MouseEvent.CLICK, true, false));
            }
            catch (e:Error)
            {
            }
        }

        private function findVisibleNamed(root:DisplayObject, namePart:String, depth:int):DisplayObject
        {
            if (root == null || depth > 20 || !root.visible)
            {
                return null;
            }
            try
            {
                if (root.name != null && root.name.indexOf(namePart) >= 0)
                {
                    return root;
                }
            }
            catch (e:Error)
            {
            }
            if (root is DisplayObjectContainer)
            {
                var c:DisplayObjectContainer = root as DisplayObjectContainer;
                var n:int = c.numChildren;
                for (var i:int = 0; i < n; i++)
                {
                    var found:DisplayObject = findVisibleNamed(c.getChildAt(i), namePart, depth + 1);
                    if (found != null)
                    {
                        return found;
                    }
                }
            }
            return null;
        }

        private function autoRecoverTick():void
        {
            var inFight:Boolean = isInFightNow();
            var now:int = getTimer();
            if (inFight && !_wasInFight)
            {
                _wasInFight = true;
                _recoverAt = 0;
                AppLog.log("fight detected");
            }
            else if (!inFight && _wasInFight)
            {
                _wasInFight = false;
                if (Boolean(_settings["autoRecover"]))
                {
                    _recoverAt = now + 1000;
                    AppLog.log("fight ended; recovery scheduled");
                }
            }
            else if (inFight && _recoverAt != 0)
            {
                _recoverAt = 0;
            }
            if (_recoverAt != 0 && now >= _recoverAt)
            {
                _recoverAt = 0;
                if (inFight || !Boolean(_settings["autoRecover"]))
                {
                    return;
                }
                try
                {
                    var pm:Object = gameClass("com.robot.core.manager.PetManager");
                    if (pm != null)
                    {
                        pm["cureAllFree"](false, false);
                        _recoverIssued++;
                        AppLog.log("auto recover issued #" + _recoverIssued);
                    }
                }
                catch (ce:Error)
                {
                    AppLog.log("auto recover failed: " + ce.name);
                }
            }
        }

        // ------------------------------------------------------------------ //
        // 字体：让官方客户端的动态文本也能显示中文
        // ------------------------------------------------------------------ //
        private function startFontSweep():void
        {
            if (_sweepTimer == null)
            {
                _sweepTimer = new Timer(2000);
                _sweepTimer.addEventListener(TimerEvent.TIMER, onFontSweep);
                _sweepTimer.start();
            }
            sweepGameFonts();
        }

        private function onFontSweep(e:TimerEvent):void
        {
            if (_gameLoader != null)
            {
                sweepGameFonts();
            }
        }

        private function sweepGameFonts():void
        {
            if (_gameLoader == null)
            {
                return;
            }
            var stack:Array = [_gameLoader];
            var visited:int = 0;
            var fixedCount:int = 0;
            var now:int = getTimer();
            while (stack.length > 0 && visited < 30000)
            {
                var obj:DisplayObject = stack.pop() as DisplayObject;
                visited++;
                if (obj == null)
                {
                    continue;
                }
                if (obj is TextField)
                {
                    var tf:TextField = obj as TextField;
                    var lastCheck:* = _fontTfSeen[tf];
                    // 已检查过的文本框每 5 秒复查一次，避免每轮都解析 htmlText 造成卡顿。
                    if (lastCheck === undefined || now - int(lastCheck) > 5000)
                    {
                        _fontTfSeen[tf] = now;
                        if (fixGameTextField(tf))
                        {
                            fixedCount++;
                        }
                    }
                }
                if (obj is DisplayObjectContainer)
                {
                    var c:DisplayObjectContainer = obj as DisplayObjectContainer;
                    var n:int = c.numChildren;
                    for (var i:int = 0; i < n; i++)
                    {
                        stack.push(c.getChildAt(i));
                    }
                }
                else if (obj is SimpleButton)
                {
                    var sb:SimpleButton = obj as SimpleButton;
                    if (sb.upState != null)
                    {
                        stack.push(sb.upState);
                    }
                    if (sb.overState != null)
                    {
                        stack.push(sb.overState);
                    }
                    if (sb.downState != null)
                    {
                        stack.push(sb.downState);
                    }
                }
            }
            _fontSweepCount++;
            _fontFixedLast = fixedCount;
            if (_fontSweepCount == 1 || (_fontSweepCount % 20 == 0 && fixedCount > 0))
            {
                AppLog.log("font sweep #" + _fontSweepCount + " nodes=" + visited + " fixed=" + fixedCount);
            }
        }

        /**
         * AseerCJK 编译在 App 主 SWF 中，只在 App 域注册时，部分子域
         * （例如 Client.swf/资源所在域）里的 TextField 设置 embedFonts=true
         * 后会出现“text 有值但整行不可见”。把只含注册代码的小 SWF 载入目标域，
         * 在目标域内执行 Font.registerFont(AseerFonts)，不重复嵌入字体文件。
         */
        private function ensureFontRegisteredIn(domain:ApplicationDomain):Boolean
        {
            if (domain == null || domain == ApplicationDomain.currentDomain || _fontRegDone[domain] === true)
            {
                return true;
            }
            if (_fontRegFailed[domain] === true || _fontRegPending[domain] === true)
            {
                return false;
            }
            _fontRegPending[domain] = true;
            try
            {
                var fontFile:File = File.applicationDirectory.resolvePath("AseerFontRegistrar.swf");
                if (!fontFile.exists)
                {
                    _fontRegFailed[domain] = true;
                    delete _fontRegPending[domain];
                    AppLog.log("font registrar missing");
                    return false;
                }
                var fs:FileStream = new FileStream();
                fs.open(fontFile, FileMode.READ);
                var bytes:ByteArray = new ByteArray();
                fs.readBytes(bytes);
                fs.close();
                var loader:Loader = new Loader();
                var context:LoaderContext = new LoaderContext(false, domain);
                context.allowCodeImport = true;
                loader.contentLoaderInfo.addEventListener(Event.COMPLETE, function(e:Event):void
                {
                    try
                    {
                        if (loader.content != null && loader.content["register"] != null)
                        {
                            loader.content["register"]();
                        }
                    }
                    catch (re:Error)
                    {
                    }
                    _fontRegDone[domain] = true;
                    delete _fontRegPending[domain];
                    _fontTfSeen = new Dictionary(true);
                    AppLog.log("font registrar loaded for game domain");
                });
                loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, function(e:IOErrorEvent):void
                {
                    _fontRegFailed[domain] = true;
                    delete _fontRegPending[domain];
                    AppLog.log("font registrar load error");
                });
                loader.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR, function(e:SecurityErrorEvent):void
                {
                    _fontRegFailed[domain] = true;
                    delete _fontRegPending[domain];
                    AppLog.log("font registrar security error");
                });
                loader.loadBytes(bytes, context);
                _fontRegLoaders.push(loader);
            }
            catch (fe:Error)
            {
                _fontRegFailed[domain] = true;
                delete _fontRegPending[domain];
                AppLog.log("font registrar failed: " + fe.message);
                return false;
            }
            return false;
        }

        private function fixGameTextField(tf:TextField):Boolean
        {
            if (tf == null || tf.type == TextFieldType.INPUT)
            {
                return false;
            }
            var text:String = tf.text;
            if (text == null || text == "")
            {
                return false;
            }
            if (tf.name != null && tf.name.indexOf("probe") == 0)
            {
                return false;
            }
            var targetFont:String = FONT;
            try
            {
                var tfDomain:ApplicationDomain = tf.loaderInfo.applicationDomain;
                if (tfDomain != null && tfDomain != ApplicationDomain.currentDomain)
                {
                    if (!ensureFontRegisteredIn(tfDomain))
                    {
                        // 子域字体尚未就绪时保留原设备字体，避免动态文字被替换成空白。
                        return false;
                    }
                }
            }
            catch (domainErr:Error)
            {
            }
            var html:String = null;
            var currentFont:String = "";
            try
            {
                html = tf.htmlText;
                currentFont = String(tf.getTextFormat().font);
            }
            catch (e:Error)
            {
                return false;
            }
            var otherFace:Boolean = html != null && htmlHasOtherFace(html, targetFont);
            if (tf.embedFonts && currentFont == targetFont && !otherFace)
            {
                return false;
            }
            try
            {
                if (html != null && html.indexOf("<") >= 0)
                {
                    var patched:String = html.replace(/face\s*=\s*("[^"]*"|'[^']*')/gi, "face=\"" + targetFont + "\"");
                    patched = patched.replace(/<font(?!\s*face)/gi, "<font face=\"" + targetFont + "\"");
                    patched = patched.replace(/<\s*\/?\s*(b|i|u|strong|em)\s*>/gi, "");
                    if (patched.toUpperCase().indexOf("<FONT") < 0)
                    {
                        patched = "<font face=\"" + targetFont + "\">" + patched + "</font>";
                    }
                    tf.embedFonts = true;
                    var dtf:TextFormat = tf.defaultTextFormat;
                    if (dtf == null)
                    {
                        dtf = new TextFormat(targetFont, 12, 0xFFFFFF);
                    }
                    dtf.font = targetFont;
                    tf.defaultTextFormat = dtf;
                    if (tf.htmlText != patched)
                    {
                        tf.htmlText = patched;
                    }
                }
                else
                {
                    var fmt:TextFormat = tf.getTextFormat();
                    if (fmt == null)
                    {
                        fmt = new TextFormat(targetFont, 12, 0xFFFFFF);
                    }
                    tf.embedFonts = true;
                    var def:TextFormat = tf.defaultTextFormat;
                    if (def == null)
                    {
                        def = new TextFormat(targetFont, 12, 0xFFFFFF);
                    }
                    def.font = targetFont;
                    fmt.font = targetFont;
                    tf.defaultTextFormat = def;
                    tf.setTextFormat(fmt);
                }
                return true;
            }
            catch (fe:Error)
            {
                return false;
            }
            return false;
        }

        private function htmlHasOtherFace(html:String, fontName:String):Boolean
        {
            if (html == null)
            {
                return false;
            }
            var re:RegExp = /face\s*=\s*["']([^"']*)["']/gi;
            var m:Object = re.exec(html);
            while (m != null)
            {
                if (String(m[1]) != fontName)
                {
                    return true;
                }
                m = re.exec(html);
            }
            return false;
        }

        // ------------------------------------------------------------------ //
        // 游戏助手设置与活动直达
        // ------------------------------------------------------------------ //
        private function onFeatureToggle(key:String, value:Boolean):void
        {
            _settings[key] = value;
            saveSettings();
            if (key == "hideUsers")
            {
                applyHideUsers();
            }
        }

        private function onFeatureSpeed(value:Number):void
        {
            _settings["speed"] = value;
            saveSettings();
            applySpeed();
            AppLog.log("speed changed to " + value);
        }

        private function onFeatureMove(x:Number, y:Number):void
        {
            _settings["menuX"] = x;
            _settings["menuY"] = y;
            saveSettings();
        }

        private function onFeatureRefresh():Boolean
        {
            AppLog.log("full restart requested");
            showToast("正在刷新登录状态，返回登录界面…", 1600);
            var result:Boolean = restartApplication();
            if (!result)
            {
                AppLog.log("restart extension unavailable");
                showToast("刷新失败：请手动关闭应用后重新打开", 3200);
            }
            return result;
        }

        /**
         * 通过自带的 RestartApp ANE 重新创建 Android Activity：
         * 结束当前 AIR 进程、清理整个游戏会话和内存状态，再重新启动到登录页。
         */
        private function restartApplication():Boolean
        {
            var result:Boolean = false;
            try
            {
                result = RestartApp.restart();
            }
            catch (e:Error)
            {
                AppLog.log("restart extension failed: " + e.message);
            }
            return result;
        }

        private function onFeatureKeyboard():void
        {
            if (!_gameReady || _virtualKeyboard == null)
            {
                return;
            }
            if (_virtualKeyboard.visible)
            {
                _virtualKeyboard.hide();
            }
            else
            {
                _virtualKeyboard.show();
            }
            AppLog.log("virtual keyboard " + (_virtualKeyboard.visible ? "shown" : "hidden"));
        }

        private function onVirtualKeyboardVisibility(on:Boolean):void
        {
            restoreGameFocus(on);
            if (_featureMenu != null)
            {
                _featureMenu.setKeyboardState(on);
            }
        }

        private function onFeatureMenuClosed():void
        {
            restoreGameFocus(true);
        }

        private function focusIsOurUi(f:InteractiveObject):Boolean
        {
            if (f == null)
            {
                return true;
            }
            if (f == stage || f == this)
            {
                return true;
            }
            var d:DisplayObject = f as DisplayObject;
            if (d == null)
            {
                return false;
            }
            if (d.stage == null)
            {
                return true;
            }
            if ((_featureMenu != null && _featureMenu.contains(d)) ||
                (_virtualKeyboard != null && _virtualKeyboard.contains(d)))
            {
                return true;
            }
            return false;
        }

        private function onStageFocusIn(e:FocusEvent):void
        {
            var f:InteractiveObject = e.target as InteractiveObject;
            if (f != null && !focusIsOurUi(f))
            {
                _lastKeyboardFocus = f;
            }
        }

        private function rememberGameFocus():void
        {
            try
            {
                if (stage == null)
                {
                    return;
                }
                var f:InteractiveObject = stage.focus;
                if (f != null && !focusIsOurUi(f))
                {
                    _lastKeyboardFocus = f;
                }
            }
            catch (e:Error)
            {
            }
        }

        private function restoreGameFocus(force:Boolean = false):void
        {
            try
            {
                if (stage == null)
                {
                    return;
                }
                var f:InteractiveObject = stage.focus;
                if (!force && f != null && !focusIsOurUi(f))
                {
                    return;
                }
                if (_lastKeyboardFocus == null)
                {
                    return;
                }
                var d:DisplayObject = _lastKeyboardFocus as DisplayObject;
                if (d != null && d.stage == null)
                {
                    _lastKeyboardFocus = null;
                    return;
                }
                if (f != _lastKeyboardFocus)
                {
                    stage.focus = _lastKeyboardFocus;
                }
            }
            catch (e:Error)
            {
            }
        }

        private function virtualKeyboardTarget():InteractiveObject
        {
            var f:InteractiveObject = null;
            try
            {
                f = stage.focus;
            }
            catch (e:Error)
            {
                f = null;
            }
            if (f != null)
            {
                if (focusIsOurUi(f))
                {
                    f = null;
                }
                else
                {
                    _lastKeyboardFocus = f;
                    return f;
                }
            }
            if (_lastKeyboardFocus != null)
            {
                var ld:DisplayObject = _lastKeyboardFocus as DisplayObject;
                if (ld == null || ld.stage != null)
                {
                    return _lastKeyboardFocus;
                }
                _lastKeyboardFocus = null;
            }
            try
            {
                if (_gameLoader != null && _gameLoader.content is InteractiveObject)
                {
                    return _gameLoader.content as InteractiveObject;
                }
            }
            catch (e2:Error)
            {
            }
            return stage;
        }

        private function onFeatureJump(code:String):Boolean
        {
            return jumpToModule(code);
        }

        private function jumpToModule(code:String):Boolean
        {
            if (!_gameReady)
            {
                return false;
            }
            var input:String = code.replace(/^\s+|\s+$/g, "");
            if (input == "")
            {
                return false;
            }
            if (/^[0-9]{1,7}$/.test(input))
            {
                try
                {
                    var mapManagerClass:Object = gameClass("com.robot.core.manager.MapManager");
                    if (mapManagerClass == null || mapManagerClass["changeMap"] == null)
                    {
                        return false;
                    }
                    mapManagerClass["changeMap"](int(Number(input)));
                    AppLog.log("map jump dispatched: " + input);
                    return true;
                }
                catch (mapErr:Error)
                {
                    AppLog.log("map jump failed: " + mapErr.name);
                    return false;
                }
            }
            var url:String = input;
            if (input.indexOf("://") < 0 && input.toLowerCase().indexOf("module/com/robot/module/") < 0)
            {
                var moduleName:String = input;
                var slash:int = moduleName.lastIndexOf("/");
                if (slash >= 0)
                {
                    moduleName = moduleName.substring(slash + 1);
                }
                var swfAt:int = moduleName.toLowerCase().lastIndexOf(".swf");
                if (swfAt > 0)
                {
                    moduleName = moduleName.substring(0, swfAt);
                }
                if (moduleName == "")
                {
                    return false;
                }
                try
                {
                    var cfg:Object = gameClass("com.robot.core.config.ClientConfig");
                    if (cfg == null)
                    {
                        return false;
                    }
                    url = String(cfg["getAppModule"](moduleName));
                }
                catch (ce:Error)
                {
                    AppLog.log("activity module url lookup failed");
                    return false;
                }
            }
            try
            {
                var moduleManager:Object = gameClass("com.robot.core.manager.ModuleManager");
                if (moduleManager == null)
                {
                    return false;
                }
                moduleManager["showModule"](url, "正在打开...", null);
                AppLog.log("activity jump dispatched");
                return true;
            }
            catch (me:Error)
            {
                AppLog.log("activity jump failed: " + me.name);
                return false;
            }
            return false;
        }

        private function loadSettings():void
        {
            _settings = {
                hideUsers: true,
                skillClear: true,
                petClear: false,
                autoRecover: true,
                autoConfirm: true,
                speed: 2.0,
                jumpCode: "",
                menuX: 904,
            menuY: 260
            };
            try
            {
                var store:SharedObject = SharedObject.getLocal(SETTINGS_SO);
                for (var key:String in _settings)
                {
                    if (store.data[key] == null)
                    {
                        continue;
                    }
                    if (key == "speed" || key == "menuX" || key == "menuY")
                    {
                        _settings[key] = Number(store.data[key]);
                    }
                    else if (key == "jumpCode")
                    {
                        // 旧版本会保存上次的活动码并回填；这会导致下一次输入/粘贴
                        // 与旧码拼接成无效模块名。1.0.9 起始终从空输入框开始。
                        _settings[key] = "";
                    }
                    else
                    {
                        _settings[key] = Boolean(store.data[key]);
                    }
                }
            }
            catch (e:Error)
            {
                AppLog.log("load settings failed: " + e.message);
            }
            var speed:Number = Number(_settings["speed"]);
            if (Math.abs(speed - 1.5) < 0.01)
            {
                _settings["speed"] = 1.5;
            }
            else if (Math.abs(speed - 2.0) < 0.01)
            {
                _settings["speed"] = 2.0;
            }
            else
            {
                _settings["speed"] = 1.0;
            }
            _settings["menuX"] = Math.max(0, Math.min(960 - 46, Number(_settings["menuX"])));
            _settings["menuY"] = Math.max(0, Math.min(560 - 46, Number(_settings["menuY"])));
            AppLog.log("settings loaded speed=" + _settings["speed"] + " hideUsers=" + _settings["hideUsers"] +
                       " skillClear=" + _settings["skillClear"] + " petClear=" + _settings["petClear"]);
        }

        private function saveSettings():void
        {
            try
            {
                var store:SharedObject = SharedObject.getLocal(SETTINGS_SO);
                for (var key:String in _settings)
                {
                    store.data[key] = _settings[key];
                }
                store.flush();
            }
            catch (e:Error)
            {
                AppLog.log("save settings failed: " + e.message);
            }
        }

        // ------------------------------------------------------------------ //
        // 提示与未捕获异常
        // ------------------------------------------------------------------ //
        private function showToast(message:String, duration:int = 4000):void
        {
            if (_toast != null)
            {
                if (_toast.parent != null)
                {
                    _toast.parent.removeChild(_toast);
                }
                _toast = null;
            }
            if (_toastTimer != null)
            {
                _toastTimer.stop();
                _toastTimer = null;
            }
            var tf:TextField = new TextField();
            tf.selectable = false;
            tf.mouseEnabled = false;
            tf.embedFonts = true;
            tf.width = 700;
            tf.height = 26;
            tf.x = 16;
            tf.y = 7;
            var fmt:TextFormat = new TextFormat(FONT, 14, 0xFFFFFF);
            fmt.align = TextFormatAlign.CENTER;
            tf.defaultTextFormat = fmt;
            tf.setTextFormat(fmt);
            tf.text = message;
            var sprite:Sprite = new Sprite();
            sprite.mouseEnabled = false;
            sprite.graphics.beginFill(0x081C30, 0.92);
            sprite.graphics.lineStyle(1, 0x2B8FB5, 0.9);
            sprite.graphics.drawRoundRect(0, 0, 732, 40, 12);
            sprite.graphics.endFill();
            sprite.addChild(tf);
            sprite.x = (960 - 732) / 2;
            sprite.y = 16;
            sprite.filters = [new DropShadowFilter(8, 90, 0x000000, 0.35, 12, 12, 1, 2, false, false, false)];
            _toast = sprite;
            addChild(_toast);
            _toastTimer = new Timer(duration, 1);
            _toastTimer.addEventListener(TimerEvent.TIMER, onToastTimer);
            _toastTimer.start();
        }

        private function onToastTimer(e:TimerEvent):void
        {
            if (_toast != null && _toast.parent != null)
            {
                _toast.parent.removeChild(_toast);
            }
            _toast = null;
            if (_toastTimer != null)
            {
                _toastTimer.stop();
                _toastTimer = null;
            }
        }

        private function onUncaught(e:UncaughtErrorEvent):void
        {
            try
            {
                var err:* = e.error;
                try
                {
                    AppLog.log("uncaught class=" + flash.utils.getQualifiedClassName(err));
                }
                catch (inner:Error)
                {
                }
                try
                {
                    AppLog.log("uncaught text=" + String(err));
                }
                catch (mErr:*)
                {
                }
                try
                {
                    if (err is Error)
                    {
                        AppLog.log("uncaught stack=" + Error(err).getStackTrace());
                    }
                }
                catch (sErr:*)
                {
                }
            }
            catch (ee:*)
            {
            }
            try
            {
                e.preventDefault();
            }
            catch (pe:*)
            {
            }
        }
    }
}
