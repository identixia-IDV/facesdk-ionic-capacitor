import { WebPlugin } from '@capacitor/core';
class IdentixiaFaceSdkWeb extends WebPlugin {
    async call() {
        throw this.unavailable('Identixia Face SDK runs on Android and iOS only');
    }
}
export const webCall = new IdentixiaFaceSdkWeb();
