using Toybox.Application;
using Toybox.WatchUi;
using Toybox.System;

class IronManApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
    }

    function onStop(state) {
    }

    function getInitialView() {
        return [ new IronManView() ];
    }
}
