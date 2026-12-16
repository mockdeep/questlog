import "./_common/globals";
import "controllers/index";
import "@hotwired/turbo-rails";
import { registerServiceWorker } from "./pwa/register";
import { session } from "@hotwired/turbo";

session.drive = false;

registerServiceWorker();
