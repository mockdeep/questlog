import "./_common/globals";
import "controllers/index";
import "@hotwired/turbo-rails";
import { registerServiceWorker } from "./pwa/register";
import { session } from "@hotwired/turbo";
import { syncPushSubscription } from "./pwa/push_sync";

session.drive = false;

registerServiceWorker();
void syncPushSubscription();
