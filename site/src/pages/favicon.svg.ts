import type { APIRoute } from "astro";
import icon from "../../../app/assets/icon/siteline.svg?raw";

export const GET: APIRoute = () => new Response(icon, { headers: { "Content-Type": "image/svg+xml" } });
