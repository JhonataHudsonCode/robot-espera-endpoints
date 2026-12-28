"""Espera única no driver da SeleniumLibrary. Não abre sessões nem faz HTTP."""
from math import isfinite
from time import monotonic, sleep
from robot.api import logger
from robot.api.deco import keyword
from robot.libraries.BuiltIn import BuiltIn
from robot.utils import timestr_to_secs

ROBOT_AUTO_KEYWORDS = False


@keyword("Validar Espera")
def validar_espera(timeout, endpoints):
    if not endpoints:
        raise AssertionError("Informe pelo menos um endpoint.")
    try:
        seconds = float(timestr_to_secs(timeout))
        if not isfinite(seconds) or seconds <= 0:
            raise ValueError
    except (TypeError, ValueError):
        raise AssertionError("Timeout inválido.") from None
    return seconds


@keyword("Aguardar Respostas")
def aguardar_respostas(seconds):
    driver = BuiltIn().get_library_instance("SeleniumLibrary").driver
    deadline = monotonic() + seconds
    while True:
        try:
            result = driver.execute_script(
                "return window.__rfEsperaApi?.ler() || 'ERRO | Monitor perdido: recarga ou mudança de contexto.';"
            )
        except Exception as exc:
            result = f"ERRO | Falha na consulta ao WebDriver ({type(exc).__name__})."
        remaining = deadline - monotonic()
        if result.startswith("OK |"):
            logger.info(result, also_console=True)
            return result
        if not result.startswith("AGUARDANDO |") or remaining <= 0:
            if remaining <= 0 and result.startswith("AGUARDANDO |"):
                result = "Timeout | " + result.partition(" | ")[2]
            logger.console(result)
            raise AssertionError(result)
        sleep(min(0.2, remaining))
