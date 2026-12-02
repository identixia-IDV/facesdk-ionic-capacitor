import { WebPlugin } from '@capacitor/core';

class IdentixiaFaceSdkWeb extends WebPlugin {
  async call(): Promise<never> {
    throw this.unavailable('Identixia Face SDK runs on Android and iOS only');
  }
}

export const webCall = new IdentixiaFaceSdkWeb();