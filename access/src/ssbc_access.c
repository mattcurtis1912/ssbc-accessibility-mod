/*
 * ssbc_access.dll - speech bridge for the Super Smash Crusade accessibility mod.
 *
 * Game Maker 8 can only pass ANSI strings and doubles to a DLL, so this
 * library converts the text and forwards it to whichever screen reader is
 * running:
 *   1. NVDA  (through nvdaControllerClient.dll, loaded from this DLL's folder)
 *   2. JAWS  (through the FreedomSci.JawsApi COM object)
 *   3. SAPI  (the built-in Windows voice) as a fallback
 *
 * Build (32-bit, from a "x86 Native Tools" prompt):
 *   cl /nologo /O2 /LD ssbc_access.c /Fe:ssbc_access.dll /link /DEF:ssbc_access.def ole32.lib oleaut32.lib user32.lib
 */
#define WIN32_LEAN_AND_MEAN
#define COBJMACROS
#include <windows.h>
#include <ole2.h>
#include <sapi.h>

typedef unsigned long (__stdcall *nvda_void_fn)(void);
typedef unsigned long (__stdcall *nvda_text_fn)(const wchar_t *);

static HMODULE      g_self = NULL;
static HMODULE      g_nvda = NULL;
static nvda_void_fn g_nvda_test = NULL;
static nvda_void_fn g_nvda_cancel = NULL;
static nvda_text_fn g_nvda_speak = NULL;

static int          g_com_ready = 0;
static IDispatch   *g_jaws = NULL;
static DISPID       g_jaws_say = 0;
static DISPID       g_jaws_stop = 0;
static ISpVoice    *g_sapi = NULL;
static int          g_last_backend = 0;

BOOL WINAPI DllMain(HINSTANCE inst, DWORD reason, LPVOID reserved)
{
    (void)reserved;
    if (reason == DLL_PROCESS_ATTACH) {
        g_self = inst;
        DisableThreadLibraryCalls(inst);
    }
    return TRUE;
}

static void ensure_com(void)
{
    if (!g_com_ready) {
        HRESULT hr = CoInitializeEx(NULL, COINIT_APARTMENTTHREADED);
        /* RPC_E_CHANGED_MODE means COM is already up in another mode: still usable. */
        g_com_ready = SUCCEEDED(hr) || hr == RPC_E_CHANGED_MODE ? 1 : -1;
    }
}

static void load_nvda(void)
{
    wchar_t path[MAX_PATH];
    wchar_t *slash;
    if (g_nvda) return;
    if (!GetModuleFileNameW(g_self, path, MAX_PATH)) return;
    slash = wcsrchr(path, L'\\');
    if (!slash) return;
    lstrcpyW(slash + 1, L"nvdaControllerClient.dll");
    g_nvda = LoadLibraryW(path);
    if (!g_nvda) return;
    g_nvda_test   = (nvda_void_fn)GetProcAddress(g_nvda, "nvdaController_testIfRunning");
    g_nvda_cancel = (nvda_void_fn)GetProcAddress(g_nvda, "nvdaController_cancelSpeech");
    g_nvda_speak  = (nvda_text_fn)GetProcAddress(g_nvda, "nvdaController_speakText");
}

static int nvda_running(void)
{
    load_nvda();
    return g_nvda_test && g_nvda_speak && g_nvda_test() == 0;
}

static int jaws_running(void)
{
    return FindWindowW(L"JFWUI2", NULL) != NULL;
}

static int load_jaws(void)
{
    CLSID clsid;
    LPOLESTR say = L"SayString", stop = L"StopSpeech";
    if (g_jaws) return 1;
    ensure_com();
    if (g_com_ready < 0) return 0;
    if (FAILED(CLSIDFromProgID(L"FreedomSci.JawsApi", &clsid))) return 0;
    if (FAILED(CoCreateInstance(&clsid, NULL, CLSCTX_ALL, &IID_IDispatch, (void **)&g_jaws))) {
        g_jaws = NULL;
        return 0;
    }
    if (FAILED(g_jaws->lpVtbl->GetIDsOfNames(g_jaws, &IID_NULL, &say, 1, LOCALE_USER_DEFAULT, &g_jaws_say))) {
        g_jaws->lpVtbl->Release(g_jaws);
        g_jaws = NULL;
        return 0;
    }
    if (FAILED(g_jaws->lpVtbl->GetIDsOfNames(g_jaws, &IID_NULL, &stop, 1, LOCALE_USER_DEFAULT, &g_jaws_stop)))
        g_jaws_stop = DISPID_UNKNOWN;
    return 1;
}

static int jaws_say(const wchar_t *text, int interrupt)
{
    VARIANTARG args[2];
    DISPPARAMS params;
    VARIANT result;
    HRESULT hr;
    if (!load_jaws()) return 0;
    /* COM argument order is reversed: args[1] = text, args[0] = flush flag. */
    VariantInit(&args[0]);
    VariantInit(&args[1]);
    args[0].vt = VT_BOOL;
    args[0].boolVal = interrupt ? VARIANT_TRUE : VARIANT_FALSE;
    args[1].vt = VT_BSTR;
    args[1].bstrVal = SysAllocString(text);
    params.rgvarg = args;
    params.cArgs = 2;
    params.rgdispidNamedArgs = NULL;
    params.cNamedArgs = 0;
    VariantInit(&result);
    hr = g_jaws->lpVtbl->Invoke(g_jaws, g_jaws_say, &IID_NULL, LOCALE_USER_DEFAULT,
                                DISPATCH_METHOD, &params, &result, NULL, NULL);
    SysFreeString(args[1].bstrVal);
    VariantClear(&result);
    return SUCCEEDED(hr);
}

static void jaws_stop(void)
{
    DISPPARAMS none = { NULL, NULL, 0, 0 };
    if (g_jaws && g_jaws_stop != DISPID_UNKNOWN)
        g_jaws->lpVtbl->Invoke(g_jaws, g_jaws_stop, &IID_NULL, LOCALE_USER_DEFAULT,
                               DISPATCH_METHOD, &none, NULL, NULL, NULL);
}

static int load_sapi(void)
{
    if (g_sapi) return 1;
    ensure_com();
    if (g_com_ready < 0) return 0;
    if (FAILED(CoCreateInstance(&CLSID_SpVoice, NULL, CLSCTX_ALL, &IID_ISpVoice, (void **)&g_sapi))) {
        g_sapi = NULL;
        return 0;
    }
    return 1;
}

static int sapi_say(const wchar_t *text, int interrupt)
{
    DWORD flags = SPF_ASYNC | SPF_IS_NOT_XML;
    if (!load_sapi()) return 0;
    if (interrupt) flags |= SPF_PURGEBEFORESPEAK;
    return SUCCEEDED(ISpVoice_Speak(g_sapi, text, flags, NULL));
}

static void sapi_stop(void)
{
    if (g_sapi) ISpVoice_Speak(g_sapi, NULL, SPF_PURGEBEFORESPEAK, NULL);
}

static wchar_t *to_wide(const char *text)
{
    int n;
    wchar_t *w;
    if (!text) text = "";
    n = MultiByteToWideChar(CP_ACP, 0, text, -1, NULL, 0);
    if (n <= 0) return NULL;
    w = (wchar_t *)HeapAlloc(GetProcessHeap(), 0, n * sizeof(wchar_t));
    if (!w) return NULL;
    MultiByteToWideChar(CP_ACP, 0, text, -1, w, n);
    return w;
}

/* Returns the backend in use: 1 = NVDA, 2 = JAWS, 3 = SAPI, 0 = none. */
__declspec(dllexport) double acc_init(void)
{
    if (nvda_running()) return g_last_backend = 1;
    if (jaws_running() && load_jaws()) return g_last_backend = 2;
    if (load_sapi()) return g_last_backend = 3;
    return g_last_backend = 0;
}

__declspec(dllexport) double acc_speak(const char *text, double interrupt)
{
    wchar_t *w = to_wide(text);
    int ok = 0, intr = interrupt != 0.0;
    if (!w) return 0;
    if (nvda_running()) {
        if (intr && g_nvda_cancel) g_nvda_cancel();
        ok = g_nvda_speak(w) == 0;
        if (ok) g_last_backend = 1;
    }
    if (!ok && jaws_running()) {
        ok = jaws_say(w, intr);
        if (ok) g_last_backend = 2;
    }
    if (!ok) {
        ok = sapi_say(w, intr);
        if (ok) g_last_backend = 3;
    }
    HeapFree(GetProcessHeap(), 0, w);
    return ok ? g_last_backend : 0;
}

__declspec(dllexport) double acc_stop(void)
{
    if (nvda_running() && g_nvda_cancel) g_nvda_cancel();
    jaws_stop();
    sapi_stop();
    return 1;
}

/* A few numbers that survive for the whole game session. Game Maker 8 cannot
 * reliably tell whether a global variable exists, so the mod keeps its
 * "already started" state here instead. Unset slots read as -1. */
#define ACC_STORE 16
static double g_store[ACC_STORE];
static int    g_store_ready = 0;

static void store_init(void)
{
    int i;
    if (g_store_ready) return;
    for (i = 0; i < ACC_STORE; i++) g_store[i] = -1;
    g_store_ready = 1;
}

__declspec(dllexport) double acc_get(double key)
{
    int i = (int)key;
    store_init();
    if (i < 0 || i >= ACC_STORE) return -1;
    return g_store[i];
}

__declspec(dllexport) double acc_set(double key, double value)
{
    int i = (int)key;
    store_init();
    if (i < 0 || i >= ACC_STORE) return 0;
    g_store[i] = value;
    return 1;
}

__declspec(dllexport) double acc_free(void)
{
    if (g_sapi) { ISpVoice_Release(g_sapi); g_sapi = NULL; }
    if (g_jaws) { g_jaws->lpVtbl->Release(g_jaws); g_jaws = NULL; }
    if (g_nvda) { FreeLibrary(g_nvda); g_nvda = NULL; g_nvda_test = NULL; g_nvda_cancel = NULL; g_nvda_speak = NULL; }
    return 1;
}
