package
{
   import com.taomee.plugins.versionManager.TaomeeVersionManager;
   import events.XMLEvent;
   import flash.display.Loader;
   import flash.display.LoaderInfo;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.display.StageQuality;
   import flash.display.StageScaleMode;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.events.SecurityErrorEvent;
   import flash.events.TimerEvent;
   import flash.events.TextEvent;
   import flash.events.UncaughtErrorEvent;
   import flash.external.ExternalInterface;
   import flash.filesystem.File;
   import flash.filesystem.FileStream;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.Rectangle;
   import flash.net.SharedObject;
   import flash.net.URLRequest;
   import flash.net.URLStream;
   import flash.system.ApplicationDomain;
   import flash.system.Capabilities;
   import flash.system.LoaderContext;
   import flash.ui.ContextMenu;
   import flash.ui.ContextMenuItem;
   import flash.utils.ByteArray;
   import flash.utils.IDataInput;
   import flash.utils.getDefinitionByName;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   import flash.utils.Timer;
   import net.AssetsLoader;
   import net.CDN;
   import net.DLLLoader;
   import net.XMLLoader;
   import ui.Alert;
   import ui.EnterText;
   import ui.Loading;
   
   [SWF(width="960", height="560", backgroundColor="#ffffff", frameRate="24")]
   public class Client extends Sprite
   {
      
      private const CONFIG_XML_URL:String = "config/seer.xml";
      private const PHASE_STALL_MS:int = 15000;
      private const PHASE_MAX_RETRIES:int = 2;
      
      private var _xmlloader:XMLLoader;
      
      private var _dllLoader:DLLLoader;
      
      private var _isDebug:Boolean;
      
      private var _loading:Loading;
      
      private var _loginLoader:Loader;
      
      private var _loginStream:URLStream;
      
      private var _dllURL:String;
      
      private var _serverURL:String;
      
      private var _loginURL:String;
      
      private var _assetsURL:String;
      
      private var _versionURL:String;
      
      private var _wordURL:String;
      
      private var _serverNameURL:String;
      
      private var _cdnURL:String;
      
      private var _serverNameXML:XML;
      
      private var _serverXML:XML;
      
      private var _updateXML:XML;
      
      private var _dllXML:XML;
      
      private var _loadTime:int;
      
      private var _loadSize:uint;
      
      private var _cdnSpeed:int;
      
      private var _cdnip:String = "";
      
      private var _loginObj:Object;
      
      private var _dangerLogin:Object;
      
      private var _assetsLoader:AssetsLoader;
      
      private var _enterTxt:EnterText;
      
      private var _nettype:String = "";
      
      private var _channel:uint;
      
      private var _sid:String;
      
      private var _cdn:CDN;

      public var aseerPhase:String = "boot";
      public var aseerError:String = "";
      public var aseerRetryCount:int = 0;

      // 仅记录下载进度和阶段完成。重试、打开连接和错误不延长应用层恢复时限。
      public var aseerProgress:int = 0;
      private var _traceCallback:Function;
      private var _dllRetryCount:int = 0;
      private var _dllRetryPending:Boolean = false;
      private var _phaseWatch:Timer;
      private var _phaseSince:int = 0;
      private var _lastProgressAt:int = 0;
      private var _lastBytesLoaded:Number = 0;
      private var _phaseRetryCount:int = 0;
      private var _phaseWatchEnded:Boolean = false;
      
      public function Client()
      {
         super();
         this.phase("boot");
         if(stage != null)
         {
            this.setQualityRecordBySo(stage);
         }
         this._enterTxt = new EnterText();
         this._enterTxt.setText("正在进入赛尔号，可能需要几分钟时间，如果长期无法加载出首页，您可尝试如下操作：\r\r" + "1、\t<font color=\'#FF0000\'>刷新</font>浏览器、清空缓存或者换个浏览器试试哟~\r\r" + "2、\t进入客服帮助页面，查看帮助信息，<a href=\'http://kf.61.com/loginerror/wenti?gid=2\' target=\'_blank\'><font color=\'#0000FF\'>点击进入</font></a>\r\r" + "3、可以前往淘米游戏客户服务中心<font color=\'#FF0000\'>kf.61.com</font>联系客服帮忙哟~");
         addChild(this._enterTxt);
         if(stage != null)
         {
            stage.stageFocusRect = false;
            stage.scaleMode = StageScaleMode.SHOW_ALL;
         }
         if(root != null)
         {
            root.scrollRect = new Rectangle(0,0,960,560);
         }
         this.registerJsCallBack();
         this.loadConfig();
         this._phaseSince = getTimer();
         this._lastProgressAt = this._phaseSince;
         this._phaseWatch = new Timer(1000);
         this._phaseWatch.addEventListener(TimerEvent.TIMER,this.onPhaseWatch);
         this._phaseWatch.start();
      }
      
      private function checkContextMenu() : void
      {
      }
      
      private function setQualityRecordBySo(param1:Stage) : void
      {
         var _loc2_:SharedObject = SharedObject.getLocal("SEER_QUALITY","/");
         if(_loc2_.data["seer_quality_value"] == 1)
         {
            param1.quality = StageQuality.MEDIUM;
         }
         else if(_loc2_.data["seer_quality_value"] == 0)
         {
            param1.quality = StageQuality.LOW;
         }
         else
         {
            param1.quality = StageQuality.HIGH;
         }
      }
      
      private function loadConfig() : void
      {
         this.phase("config-load");
         this.loadXML(this.CONFIG_XML_URL + "?" + Math.random(),this.onConfigXMLComplete);
      }
      
      private function onConfigXMLComplete(param1:XMLEvent) : void
      {
         this.phase("config-loaded");
         var _loc2_:XML = param1.data;
         this.disposeXMLLoader();
         this.aseerError = "";
         this._isDebug = Boolean(int(_loc2_.@debug));
         this._dllURL = String(_loc2_.dll);
         this._serverURL = String(_loc2_.server);
         this.checkServer();
         this._loginURL = String(_loc2_.login);
         this.checkLoginToggle();
         this._assetsURL = String(_loc2_.assets);
         this._versionURL = String(_loc2_.version);
         this._wordURL = String(_loc2_.word);
         this._serverNameURL = String(_loc2_.serverName);
         this.loaderVersion();
      }

      private function loadXML(param1:String, param2:Function) : void
      {
         this.disposeXMLLoader();
         this._lastBytesLoaded = 0;
         this._xmlloader = new XMLLoader();
         this._xmlloader.addEventListener(XMLEvent.COMPLETE,param2);
         this._xmlloader.addEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
         this._xmlloader.addEventListener(IOErrorEvent.IO_ERROR,this.onPhaseLoadError);
         this._xmlloader.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onPhaseLoadError);
         this._xmlloader.load(param1);
      }

      /**
       * 在登录组件出现前，任何配置/服务器列表读取都可能因网络抖动永久不返回。
       * 这些阶段原本没有统一超时，表现为一直停在登录前界面。每个阶段按“最近一次
       * 进度事件”计时，15 秒无进展就重试当前阶段，最多 2 次；有进度事件时计时重置。
       */
      private function onPhaseWatch(param1:TimerEvent) : void
      {
         if(this._phaseWatchEnded || this.aseerPhase == "login-ready")
         {
            this.stopPhaseWatch();
            return;
         }
         var _loc2_:int = getTimer();
         if(_loc2_ - this._lastProgressAt < this.PHASE_STALL_MS)
         {
            return;
         }
         // 版本管理器独立重试，避免重复请求和回调。
         if(this.aseerPhase == "version-load" || this.aseerPhase == "all-dlls-loaded" ||
            this.aseerPhase == "main-entry-setup" ||
            this.aseerPhase == "main-entry-returned" || this.aseerPhase == "entering")
         {
            return;
         }
         if(this._phaseRetryCount >= this.PHASE_MAX_RETRIES)
         {
            if(this.aseerError == "")
            {
               this.aseerError = "phase-stalled";
               this.clientLog("client phase stalled; retries exhausted phase=" + this.aseerPhase);
            }
            return;
         }
         this._phaseRetryCount++;
         this._lastProgressAt = _loc2_;
         this.clientLog("client phase stalled; auto retry " + this._phaseRetryCount + "/" +
                        this.PHASE_MAX_RETRIES + " phase=" + this.aseerPhase);
         this.retryCurrentPhase();
      }

      private function stopPhaseWatch() : void
      {
         this._phaseWatchEnded = true;
         if(this._phaseWatch != null)
         {
            this._phaseWatch.stop();
            this._phaseWatch.removeEventListener(TimerEvent.TIMER,this.onPhaseWatch);
            this._phaseWatch = null;
         }
      }

      private function retryCurrentPhase() : void
      {
         switch(this.aseerPhase)
         {
            case "config-load":
               this.loadConfig();
               break;
            case "version-loaded":
               this.onVersionComplete();
               break;
            case "assets-loaded":
               this.loadServerXML();
               break;
            case "server-xml-loaded":
               this.loadWordXML();
               break;
            case "word-xml-loaded":
               this.loadDllXML();
               break;
            case "dll-xml-loaded":
               this.loadServerNameXML();
               break;
            case "dll-preload":
            case "dll-loading":
            case "dll-retry-1":
            case "dll-retry-2":
               if(this._dllLoader != null && !this._dllRetryPending)
               {
                  if(this._dllRetryCount < 2)
                  {
                     this._dllRetryCount++;
                     this.aseerRetryCount = this._dllRetryCount;
                     this.clientLog("client dll stalled; restart current download " + this._dllRetryCount + "/2");
                     this._dllLoader.retryCurrent();
                  }
                  else
                  {
                     this.aseerError = "dll-load-failed";
                     this.phase("dll-failed");
                  }
               }
               break;
         }
      }

      private function onPhaseLoadError(param1:Event) : void
      {
         this.clientLog("client phase load error; phase=" + this.aseerPhase + " type=" + param1.type);
         if(this._phaseRetryCount < this.PHASE_MAX_RETRIES)
         {
            this._phaseRetryCount++;
            this._lastProgressAt = getTimer();
            this.clientLog("client phase retry begin " + this._phaseRetryCount + "/" +
                           this.PHASE_MAX_RETRIES + " phase=" + this.aseerPhase);
            this.retryCurrentPhase();
         }
         else if(this.aseerError == "")
         {
            this.aseerError = "phase-load-failed";
         }
      }

      private function disposeXMLLoader() : void
      {
         if(this._xmlloader == null)
         {
            return;
         }
         var _loc1_:XMLLoader = this._xmlloader;
         this._xmlloader = null;
         try
         {
            _loc1_.removeEventListener(XMLEvent.COMPLETE,this.onConfigXMLComplete);
            _loc1_.removeEventListener(XMLEvent.COMPLETE,this.onServerXMLComplete);
            _loc1_.removeEventListener(XMLEvent.COMPLETE,this.onWordXMLComplete);
            _loc1_.removeEventListener(XMLEvent.COMPLETE,this.onDllXMLComplete);
            _loc1_.removeEventListener(XMLEvent.COMPLETE,this.onServerNameXMLComplete);
            _loc1_.removeEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
            _loc1_.removeEventListener(IOErrorEvent.IO_ERROR,this.onPhaseLoadError);
            _loc1_.removeEventListener(IOErrorEvent.IO_ERROR,this.onServerListError);
            _loc1_.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onPhaseLoadError);
            _loc1_.destroy();
         }
         catch(e:Error)
         {
         }
      }

      private function loadServerXML() : void
      {
         this.loadXML(TaomeeVersionManager.getInstance().getVerURLByNameSpace(this._serverURL),this.onServerXMLComplete);
      }

      private function loadWordXML() : void
      {
         this.loadXML(TaomeeVersionManager.getInstance().getVerURLByNameSpace(this._wordURL),this.onWordXMLComplete);
      }

      private function loadDllXML() : void
      {
         this.loadXML(TaomeeVersionManager.getInstance().getVerURLByNameSpace(this._dllURL),this.onDllXMLComplete);
      }

      private function loadServerNameXML() : void
      {
         this.loadXML(TaomeeVersionManager.getInstance().getVerURLByNameSpace(this._serverNameURL),this.onServerNameXMLComplete);
      }
      
      private function checkServer() : void
      {
      }
      
      private function checkLoginToggle() : void
      {
         var _loc1_:SharedObject = SharedObject.getLocal("login_toggle","/");
         if(_loc1_.data["module_name"] == "new")
         {
            this._loginURL = "dll/Login2015.swf";
         }
      }
      
      private function loaderVersion() : void
      {
         this.phase("version-load");
         var _loc1_:TaomeeVersionManager = TaomeeVersionManager.getInstance();
         TaomeeVersionManager.getInstance().devModeEnabled = this._isDebug;
         _loc1_.load(this._versionURL,this.onVersionComplete,this.onLoadingProgress,
            this.PHASE_MAX_RETRIES,this.onVersionFailed);
      }

      private function onVersionFailed() : void
      {
         this.aseerError = "version-load-failed";
      }
      
      private function onVersionComplete() : void
      {
         this.phase("version-loaded");
         this.aseerError = "";
         this.disposeAssetsLoader();
         this._lastBytesLoaded = 0;
         this._assetsLoader = new AssetsLoader(this._assetsURL);
         this._assetsLoader.addEventListener(Event.OPEN,this.onAssetsOpen);
         this._assetsLoader.addEventListener(Event.COMPLETE,this.onAssetsComplete);
         this._assetsLoader.loader.contentLoaderInfo.addEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
         this._assetsLoader.loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onAssetsError);
         this._assetsLoader.loader.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onAssetsError);
      }

      private function disposeAssetsLoader() : void
      {
         if(this._assetsLoader == null)
         {
            return;
         }
         var _loc1_:AssetsLoader = this._assetsLoader;
         this._assetsLoader = null;
         try
         {
            _loc1_.removeEventListener(Event.OPEN,this.onAssetsOpen);
            _loc1_.removeEventListener(Event.COMPLETE,this.onAssetsComplete);
            var _loc2_:LoaderInfo = _loc1_.loader.contentLoaderInfo;
            _loc2_.removeEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
            _loc2_.removeEventListener(IOErrorEvent.IO_ERROR,this.onAssetsError);
            _loc2_.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onAssetsError);
            _loc1_.loader.close();
            _loc1_.loader.unload();
         }
         catch(e:Error)
         {
         }
      }

      private function onAssetsError(param1:Event) : void
      {
         this.onPhaseLoadError(param1);
      }
      
      private function onAssetsOpen(param1:Event) : void
      {
         this._loadTime = getTimer();
      }
      
      private function setGrayscale() : ColorMatrixFilter
      {
         var _loc1_:Number = 0.299;
         var _loc2_:Number = 0.587;
         var _loc3_:Number = 0.114;
         return new ColorMatrixFilter([_loc1_,_loc2_,_loc3_,0,0,_loc1_,_loc2_,_loc3_,0,0,_loc1_,_loc2_,_loc3_,0,0,0,0,0,1,0]);
      }
      
      private function onAssetsComplete(param1:Event) : void
      {
         this.phase("assets-loaded");
         this.aseerError = "";
         var _loc6_:Class = null;
         var _loc9_:Array = null;
         this._assetsLoader.removeEventListener(Event.OPEN,this.onAssetsOpen);
         this._assetsLoader.removeEventListener(Event.COMPLETE,this.onAssetsComplete);
         this._assetsLoader.loader.contentLoaderInfo.removeEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
         this._assetsLoader.loader.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR,this.onAssetsError);
         this._assetsLoader.loader.contentLoaderInfo.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onAssetsError);
         removeChild(this._enterTxt);
         this._enterTxt = null;
         this._loadTime = getTimer() - this._loadTime;
         this._loadSize = this._assetsLoader.loader.contentLoaderInfo.bytesTotal;
         this._cdnSpeed = this._loadSize * 1000 / this._loadTime;
         var _loc2_:Date = new Date(2023,9,6,0,0,0);
         var _loc3_:Date = new Date();
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         if(_loc3_ < _loc2_)
         {
            _loc5_ = 1;
         }
         else
         {
            _loc5_ = 0;
         }
         _loc5_ = 0;
         if(_loc5_ == 1)
         {
            _loc6_ = this._assetsLoader.getClassFromLoader("mainBG_temp");
         }
         else
         {
            _loc6_ = this._assetsLoader.getClassFromLoader("mainBG");
         }
         var _loc7_:MovieClip = new _loc6_() as MovieClip;
         _loc7_.cacheAsBitmap = true;
         _loc7_.mouseEnabled = false;
         addChildAt(_loc7_,0);
         Alert.setup(this,this._assetsLoader.getClassFromLoader("LoadingAlert_Mc"));
         this._loading = new Loading();
         this._loading.setup(this._assetsLoader.getClassFromLoader("titlePercentLoading"));
         this._loading.show(stage);
         var _loc8_:Date = new Date();
         if(_loc8_.fullYear == 2022 && _loc8_.month == 11 && _loc8_.date == 6)
         {
            _loc9_ = this.filters;
            _loc9_.push(this.setGrayscale());
            this.filters = _loc9_;
            this._loading.getMainui().filters = _loc9_;
         }
         this.loadServerXML();
      }
      
      private function onServerXMLComplete(param1:XMLEvent) : void
      {
         this.phase("server-xml-loaded");
         this._serverXML = param1.data;
         this.disposeXMLLoader();
         this.aseerError = "";
         this.loadWordXML();
      }
      
      private function onWordXMLComplete(param1:XMLEvent) : void
      {
         this.phase("word-xml-loaded");
         this._updateXML = param1.data;
         this._loading.parseLang = this._updateXML.elements("loading")[0];
         this._loading.startTip();
         this.disposeXMLLoader();
         this.aseerError = "";
         this.loadDllXML();
      }
      
      private function onDllXMLComplete(param1:XMLEvent) : void
      {
         this.phase("dll-xml-loaded");
         this._dllXML = param1.data;
         this.disposeXMLLoader();
         this.aseerError = "";
         this.loadServerNameXML();
      }
      
      private function onServerNameXMLComplete(param1:XMLEvent) : void
      {
         this.phase("server-name-loaded");
         this._serverNameXML = param1.data;
         this.disposeXMLLoader();
         this.aseerError = "";
         var _loc2_:Object = loaderInfo.parameters;
         if(_loc2_)
         {
            this._channel = uint(_loc2_["channel"]);
            this._nettype = String(_loc2_["nettype"]);
         }
         this._cdnURL = this._serverXML.ipConfig.cdn.@url;
         this.loadDLL();
      }
      
      private function onServerListError(param1:IOErrorEvent) : void
      {
         this.aseerError = "server-name-load-failed";
         this.phase("server-name-failed");
         this.clientLog("client server-name load error " + param1.text);
      }
      
      private function loadDLL() : void
      {
         this.phase("dll-preload");
         this._dllLoader = new DLLLoader();
         this._dllLoader.trace = this.clientLog;
         this._dllLoader.onDllSuccess = this.onDllSuccess;
         this._dllLoader.addEventListener(Event.OPEN,this.onDLLOpen);
         this._dllLoader.addEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
         this._dllLoader.addEventListener(Event.COMPLETE,this.onDLLComplete);
         this._dllLoader.addEventListener(IOErrorEvent.IO_ERROR,this.onDLLError);
         this._dllLoader.doLoad(this._dllXML.elements("Dll")[0],!this._isDebug);
      }
      
      private function onDLLError(param1:IOErrorEvent) : void
      {
         if(this._dllLoader == null)
         {
            return;
         }
         var detail:String = param1 != null && param1.text != null ? param1.text : "dll io error";
         this.clientLog("client dll error: " + detail);
         if(this._dllRetryPending)
         {
            return;
         }
         if(this._dllRetryCount < 2)
         {
            this._dllRetryCount++;
            this.aseerRetryCount = this._dllRetryCount;
            this.aseerError = "";
            this.phase("dll-retry-" + this._dllRetryCount);
            try
            {
               if(this._loading != null)
               {
                  this._loading.title = "加载不完整，正在重试 (" + this._dllRetryCount + "/2)";
               }
            }
            catch(titleErr:Error)
            {
            }
            var self:Client = this;
            var loader:DLLLoader = this._dllLoader;
            this._dllRetryPending = true;
            setTimeout(function():void
            {
               self._dllRetryPending = false;
               if(self._dllLoader == null || self._dllLoader != loader)
               {
                  return;
               }
               self.clientLog("client dll retry start " + self._dllRetryCount + "/2");
               loader.retryCurrent();
            },1500);
            return;
         }
         this.aseerError = "dll-load-failed";
         this.phase("dll-failed");
         try
         {
            if(this._loading != null)
            {
               this._loading.title = "资源加载失败，请检查网络后重新进入";
            }
         }
         catch(failTitleErr:Error)
         {
         }
      }
      
      private function onDLLOpen(param1:TextEvent) : void
      {
         this._lastProgressAt = getTimer();
         this._lastBytesLoaded = 0;
         this.phase("dll-loading");
         this._loading.title = param1.text;
      }
      
      private function onDLLComplete(param1:Event) : void
      {
         this._lastProgressAt = getTimer();
         this._dllRetryCount = 0;
         this._dllRetryPending = false;
         this.aseerRetryCount = 0;
         this.aseerError = "";
         if(this._dllLoader.isOne)
         {
            this.phase("login-component-loading");
            this.loadLogin();
            return;
         }
         this.phase("all-dlls-loaded");
         this.allDLLComplete();
      }
      
      private function loadLogin() : void
      {
         this.phase("login-loading");
         this.clientLog("loadLogin enter " + this._loginURL);
         this._loading.title = "正在加载登录界面";
         this._loginLoader = new Loader();
         this._loginLoader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onLoginComplete);
         this._loginLoader.contentLoaderInfo.addEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
         this._loginLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onIoError);
         this._loginLoader.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onLoginSecurityError);
         this._loginLoader.contentLoaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR,this.onLoginUncaught);
         this._loginStream = new URLStream();
         this._loginStream.addEventListener(Event.COMPLETE,this.onLoginDownloaded);
         this._loginStream.addEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
         this._loginStream.addEventListener(IOErrorEvent.IO_ERROR,this.onIoError);
         var _loc1_:URLRequest = new URLRequest("app:/Login.swf");
         this.clientLog("loadLogin url=" + _loc1_.url);
         this._loginStream.load(_loc1_);
         this.clientLog("loadLogin stream.load returned");
      }
      
      private function clientLog(param1:String) : void
      {
         if(this._traceCallback != null)
         {
            try
            {
               this._traceCallback(param1);
            }
            catch(traceErr:Error)
            {
            }
         }
      }
      
      public function setTraceCallback(param1:Function) : void
      {
         this._traceCallback = param1;
      }
      
      private function phase(param1:String) : void
      {
         if(this.aseerPhase == param1)
         {
            return;
         }
         if(param1 == "config-loaded" || param1 == "version-loaded" || param1 == "assets-loaded" ||
            param1 == "server-xml-loaded" || param1 == "word-xml-loaded" || param1 == "dll-xml-loaded" ||
            param1 == "server-name-loaded" || param1 == "login-component-loading" || param1 == "login-downloaded")
         {
            this.aseerProgress++;
         }
         this.aseerPhase = param1;
         this._phaseSince = getTimer();
         this._lastProgressAt = this._phaseSince;
         this._lastBytesLoaded = 0;
         this._phaseRetryCount = 0;
         this.clientLog("client phase=" + param1);
         if(param1 == "login-ready")
         {
            this.stopPhaseWatch();
         }
      }
      
      private function onDllSuccess(param1:String) : void
      {
         this._dllRetryCount = 0;
         this._dllRetryPending = false;
         this.aseerRetryCount = 0;
         this.aseerError = "";
         this.clientLog("client dll loaded " + param1);
      }
      
      private function onLoginDownloaded(param1:Event) : void
      {
         this.phase("login-downloaded");
         var bytes:ByteArray = new ByteArray();
         this._loginStream.readBytes(bytes);
         this._loginStream.close();
         this.clientLog("login downloaded len=" + bytes.length + " sig=" + String.fromCharCode(bytes[0],bytes[1],bytes[2]));
         var _loc2_:LoaderContext = new LoaderContext(false,ApplicationDomain.currentDomain);
         _loc2_.allowCodeImport = true;
         this._loginLoader.loadBytes(bytes,_loc2_);
         this.clientLog("login loadBytes returned");
      }
      
      private function onLoginUncaught(param1:UncaughtErrorEvent) : void
      {
         var detail:String = "" + param1.error;
         try
         {
            if(param1.error is Error)
            {
               detail += " stack=" + Error(param1.error).getStackTrace();
            }
         }
         catch(stackErr:*)
         {
         }
         this.clientLog("login UNCAUGHT " + detail);
         this.aseerError = "login-component-error";
         this.phase("login-component-error");
      }
      
      private function onLoginSecurityError(param1:SecurityErrorEvent) : void
      {
         this.clientLog("login SECURITY_ERROR " + param1.text);
         this.aseerError = "login-security-error";
         this.phase("login-security-error");
      }
      
      private function onLoginComplete(param1:Event) : void
      {
         this.phase("login-ready");
         var event:Event;
         var loaderInfo:LoaderInfo;
         this.clientLog("login COMPLETE");
         event = param1;
         loaderInfo = event.target as LoaderInfo;
         loaderInfo.removeEventListener(Event.COMPLETE,this.onLoginComplete);
         loaderInfo.removeEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
         loaderInfo.removeEventListener(IOErrorEvent.IO_ERROR,this.onIoError);
         this._loading.hide();
         loaderInfo.content["nettype"] = this._nettype;
         loaderInfo.content["successCallBack"] = this.onLoginSuccess;
         loaderInfo.content["cdnSpeed"] = this._cdnSpeed;
         loaderInfo.content["versionManager"] = TaomeeVersionManager;
         loaderInfo.content["setXmlInfo"](this._serverXML,this._serverNameXML);
         loaderInfo.content["setLoading"](this._assetsLoader.getClassFromLoader("titlePercentLoading"),this._updateXML.elements("loading")[0]);
         try
         {
            loaderInfo.content["isDebug"] = this._isDebug;
         }
         catch(error:Error)
         {
         }
         addChild(loaderInfo.content);
         this.getCdnAddress();
      }
      
      public function onLoginSuccess(param1:String, param2:uint, param3:uint, param4:ByteArray, param5:IDataInput, param6:Boolean, param7:String, param8:uint, param9:Boolean, param10:Object, param11:Object) : void
      {
         this.phase("entering");
         this.clientLog("onLoginSuccess enter");
         try
         {
            this._loginLoader.content["destroy"]();
            this.clientLog("login destroy ok");
         }
         catch(dtorErr:Error)
         {
            this.clientLog("login destroy failed " + dtorErr.name + " id=" + dtorErr.errorID + " msg=" + dtorErr.message);
            throw dtorErr;
         }
         if(contains(this._loginLoader.content))
         {
            removeChild(this._loginLoader.content);
         }
         try
         {
            this._loginLoader.unloadAndStop();
         }
         catch(e:*)
         {
         }
         this.clientLog("login unload returned");
         this._loginLoader = null;
         this._loginObj = {};
         this._loginObj.ip = param1;
         this._loginObj.port = param2;
         this._loginObj.userID = param3;
         this._loginObj.session = param4;
         this._loginObj.friendData = param5;
         this._loginObj.isSavaPwd = param6;
         this._loginObj.pwd = param7;
         this._loginObj.serverID = param8;
         this._loginObj.isNewUser = param9;
         this._dangerLogin = param10;
         this._loginObj.loginIDInfo = param11;
         this.clientLog("loginObj filled; showing loading");
         this._loading.show(stage);
         this._dllLoader.userId = param3;
         this.clientLog("starting remaining dlls");
         this._dllLoader.beginLoad();
         this.clientLog("onLoginSuccess end");
      }
      
      private function allDLLComplete() : void
      {
         this.phase("main-entry-setup");
         var _loc1_:uint = 0;
         this._dllLoader.removeEventListener(Event.OPEN,this.onDLLOpen);
         this._dllLoader.removeEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
         this._dllLoader.removeEventListener(Event.COMPLETE,this.onDLLComplete);
         this._dllLoader.removeEventListener(IOErrorEvent.IO_ERROR,this.onDLLError);
         this._dllLoader = null;
         if(this._loginObj)
         {
            _loc1_ = uint(this._loginObj.serverID);
         }
         var _loc2_:* = getDefinitionByName("com.robot.app.MainEntry");
         _loc2_.setXML(this._serverXML,this._serverNameXML,this._updateXML,this._dllXML.elements("Bean")[0]);
         _loc2_.setConfig(this._assetsLoader.loader,TaomeeVersionManager,this._cdnSpeed,_loc1_);
         this._loading.destroy();
         this._loading = null;
         this._serverNameXML = null;
         this._serverXML = null;
         this._updateXML = null;
         this._dllXML = null;
         this._assetsLoader = null;
         try
         {
            _loc2_.setup(this,this._loginObj.ip,this._loginObj.port,this._loginObj.userID,this._loginObj.session,this._loginObj.friendData,this._loginObj.isSavaPwd,this._loginObj.pwd,this._cdnip,this._isDebug,this._loginObj.isNewUser,this._dangerLogin,contextMenu,this._loginObj.loginIDInfo);
         }
         catch(setupErr:Error)
         {
            this.aseerError = "main-setup-failed";
            this.clientLog("client main setup failed: " + String(setupErr));
            this.phase("main-setup-failed");
            throw setupErr;
         }
         this.phase("main-entry-returned");
         this._loginObj = null;
      }
      
      private function onIoError(param1:IOErrorEvent) : void
      {
         this.clientLog("client login load error " + param1.text);
         this.aseerError = "login-load-failed";
         this.phase("login-load-error");
         var _loc2_:LoaderInfo = param1.target as LoaderInfo;
         _loc2_.removeEventListener(Event.COMPLETE,this.onLoginComplete);
         _loc2_.removeEventListener(ProgressEvent.PROGRESS,this.onLoadingProgress);
         _loc2_.removeEventListener(IOErrorEvent.IO_ERROR,this.onIoError);
         this._loadSize = 0;
         this._loadTime = 0;
         this.getCdnAddress();
         this._loading.destroy();
         this._loading = null;
         throw new Error(param1.text);
      }
      
      private function getCdnAddress() : void
      {
         if(this._cdn == null)
         {
            this._cdn = new CDN(this._loadTime,this._loadSize);
         }
         this._cdn.addEventListener(Event.COMPLETE,this.onGetCdnComplete);
         this._cdn.getAddress(this._cdnURL,this._isDebug);
      }
      
      private function onGetCdnComplete(param1:Event) : void
      {
         if(!this._cdn)
         {
            return;
         }
         this._cdn.removeEventListener(Event.COMPLETE,this.onGetCdnComplete);
         this._cdnip = this._cdn.ip;
         if(this._loginLoader.content)
         {
            this._loginLoader.content["cdnIP"] = this._cdn.ip;
         }
         this._cdn = null;
      }
      
      private function onLoadingProgress(param1:ProgressEvent) : void
      {
         if(param1.bytesLoaded <= 0 || param1.bytesLoaded == this._lastBytesLoaded)
         {
            return;
         }
         this._lastBytesLoaded = param1.bytesLoaded;
         this.aseerProgress++;
         this._lastProgressAt = getTimer();
         if(this._loading == null)
         {
            return;
         }
         if(param1.bytesTotal == 0 || isNaN(param1.bytesTotal))
         {
            return;
         }
         this._loading.percent = Math.floor(param1.bytesLoaded / param1.bytesTotal * 100);
      }
      
      private function get VersionView() : String
      {
         var _loc1_:Date = TaomeeVersionManager.getInstance().lastModifiedDate as Date;
         return _loc1_.fullYear + "." + (_loc1_.getMonth() + 1) + "." + _loc1_.getDate() + " " + _loc1_.toString().split(" ")[3];
      }
      
      private function registerJsCallBack() : void
      {
         try
         {
            ExternalInterface.addCallback("getSession",this.getSession);
            ExternalInterface.addCallback("kickOffFun",this.kickOffFun);
         }
         catch(e:Error)
         {
         }
      }
      
      private function kickOffFun() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         try
         {
            _loc1_ = getDefinitionByName("com.robot.app.ParseSocketError");
            if(_loc1_)
            {
               _loc1_.parse(30000,1001);
               _loc2_ = getDefinitionByName("com.robot.core.net.SocketConnection");
               if(_loc2_)
               {
                  _loc2_.mainSocket.close();
               }
            }
            else
            {
               _loc1_ = getDefinitionByName("com.robot.login.manager.LoginSocketError");
               if(_loc1_)
               {
                  _loc1_.parse(5017);
               }
            }
         }
         catch(e:Error)
         {
         }
      }
      
      public function getSession() : void
      {
         var _loc1_:Object = null;
         try
         {
            _loc1_ = getDefinitionByName("com.robot.app.systems.GetSession");
            if(_loc1_)
            {
               _loc1_.getSession(true);
            }
         }
         catch(e:Error)
         {
         }
      }
   }
}
