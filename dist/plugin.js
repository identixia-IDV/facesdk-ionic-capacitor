var IdentixiaFaceSdkCapacitor = (function (exports, core) {
    'use strict';

    const LINKING_ERROR = "The package '@identixia/facesdk-capacitor' is not linked. Run `npx cap sync` after install.";
    const plugin = core.registerPlugin('IdentixiaFaceSdk', {
        web: () => Promise.resolve().then(function () { return web; }).then((m) => m.webCall),
    });
    async function invoke(method, params) {
        let raw;
        try {
            raw = await plugin.call({ method, params });
        }
        catch (e) {
            const err = new Error(LINKING_ERROR);
            err.cause = e;
            throw err;
        }
        if (raw && typeof raw === 'object' && raw !== null && 'value' in raw) {
            return raw.value;
        }
        return raw;
    }
    /** Identixia Face SDK 1.3.0 — same surface as Flutter / React Native. */
    const IdentixiaFaceSdk = {
        initialize: (licenseKey = '', threadCount = 0) => invoke('initialize', { licenseKey, threadCount }),
        close: () => invoke('close'),
        getStatus: () => invoke('getStatus'),
        getLicense: () => invoke('getLicense'),
        getCapabilities: () => invoke('getCapabilities'),
        getVersionInfo: () => invoke('getVersionInfo'),
        getMachineCode: () => invoke('getMachineCode'),
        detect: (imageBase64, options) => invoke('detect', { imageBase64, options: options ? JSON.stringify(options) : undefined }),
        detectLargest: (imageBase64, options) => invoke('detectLargest', { imageBase64, options: options ? JSON.stringify(options) : undefined }),
        extractTemplate: (imageBase64, faceIndex = 0, options) => invoke('extractTemplate', {
            imageBase64,
            faceIndex,
            options: options ? JSON.stringify(options) : undefined,
        }),
        compare: (probeTemplate, referenceTemplate) => invoke('compare', { probeTemplate, referenceTemplate }),
        verify: (probeImageBase64, referenceTemplate, matchThreshold = 0.80) => invoke('verify', { probeImageBase64, referenceTemplate, matchThreshold }),
        checkLiveness: (imageBase64) => invoke('checkLiveness', { imageBase64 }),
        idvCheck: (probeImageBase64, referenceTemplate, requireLiveness = true, matchThreshold = 0.80) => invoke('idvCheck', {
            probeImageBase64,
            referenceTemplate,
            requireLiveness,
            matchThreshold,
        }),
        identify: (probeImageBase64, gallery, matchThreshold = 0.80, maxCandidates = 5) => invoke('identify', {
            probeImageBase64,
            gallery: JSON.stringify(gallery),
            matchThreshold,
            maxCandidates,
        }),
        activeLivenessStart: (policy) => invoke('activeLivenessStart', policy ? { policy: JSON.stringify(policy) } : {}),
        activeLivenessSubmitFrame: (sessionId, imageBase64) => invoke('activeLivenessSubmitFrame', { sessionId, imageBase64 }),
        activeLivenessCancel: (sessionId) => invoke('activeLivenessCancel', { sessionId }),
        activeLivenessGetState: (sessionId) => invoke('activeLivenessGetState', { sessionId }),
        activeLivenessGetResult: (sessionId) => invoke('activeLivenessGetResult', { sessionId }),
        trackerCreate: () => invoke('trackerCreate'),
        trackerFeed: (trackerId, imageBase64) => invoke('trackerFeed', { trackerId, imageBase64 }),
        trackerSetName: (trackerId, trackId, name) => invoke('trackerSetName', { trackerId, trackId, name }),
        trackerName: (trackerId, trackId) => invoke('trackerName', { trackerId, trackId }),
        trackerLock: (trackerId, trackId) => invoke('trackerLock', { trackerId, trackId }),
        trackerUnlock: (trackerId, trackId) => invoke('trackerUnlock', { trackerId, trackId }),
        trackerPurge: (trackerId, trackId) => invoke('trackerPurge', { trackerId, trackId }),
        trackerTemplateFor: (trackerId, trackId) => invoke('trackerTemplateFor', { trackerId, trackId }),
        trackerMatch: (trackerId, template, threshold = 0.8, maxCount = 5) => invoke('trackerMatch', { trackerId, template, threshold, maxCount }),
        trackerSave: (trackerId, filePath) => invoke('trackerSave', { trackerId, filePath }),
        trackerLoad: (trackerId, filePath) => invoke('trackerLoad', { trackerId, filePath }),
        trackerClose: (trackerId) => invoke('trackerClose', { trackerId }),
    };

    class IdentixiaFaceSdkWeb extends core.WebPlugin {
        async call() {
            throw this.unavailable('Identixia Face SDK runs on Android and iOS only');
        }
    }
    const webCall = new IdentixiaFaceSdkWeb();

    var web = /*#__PURE__*/Object.freeze({
        __proto__: null,
        webCall: webCall
    });

    exports.IdentixiaFaceSdk = IdentixiaFaceSdk;
    exports.default = IdentixiaFaceSdk;

    Object.defineProperty(exports, '__esModule', { value: true });

    return exports;

})({}, core);
//# sourceMappingURL=plugin.js.map
