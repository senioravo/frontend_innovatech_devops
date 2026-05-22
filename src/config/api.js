const apiBase = import.meta.env.VITE_API_BASE_URL ?? "";
const ventasBase = import.meta.env.VITE_VENTAS_API_URL ?? apiBase;
const despachosBase = import.meta.env.VITE_DESPACHOS_API_URL ?? apiBase;

export const ventasApiUrl = `${ventasBase}/api/v1/ventas`;
export const despachosApiUrl = `${despachosBase}/api/v1/despachos`;
