"""Configuração de logging com rotação para o Escritório 3D.
Não enche o disco: usa RotatingFileHandler com limite de tamanho e contagem.
"""
import logging
import logging.handlers
import os


def configurar_logging(nome: str, pasta_logs: str = None, nivel: int = logging.INFO,
                       max_bytes: int = 5 * 1024 * 1024, backup_count: int = 7) -> logging.Logger:
    """
    Configura logger com rotação de arquivos.

    Args:
        nome: Nome do logger (ex.: 'escritorio', 'ciclo', 'ciclo_alt')
        pasta_logs: Pasta onde salvar os logs (padrão: ~/projetos/escritorio/logs)
        nivel: Nível de logging (padrão: INFO)
        max_bytes: Tamanho máximo de cada arquivo antes de rotacionar (padrão: 5 MB)
        backup_count: Quantos arquivos de backup manter (padrão: 7)

    Returns:
        Logger configurado
    """
    if pasta_logs is None:
        pasta_logs = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "logs")
    pasta_logs = os.path.abspath(pasta_logs)
    os.makedirs(pasta_logs, exist_ok=True)

    logger = logging.getLogger(nome)
    logger.setLevel(nivel)

    # Evita handlers duplicados se chamado múltiplas vezes
    if logger.handlers:
        return logger

    # Formato padronizado
    fmt = logging.Formatter(
        "%(asctime)s | %(levelname)-8s | %(name)s | %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S"
    )

    # Handler para arquivo com rotação
    arquivo_log = os.path.join(pasta_logs, f"{nome}.log")
    file_handler = logging.handlers.RotatingFileHandler(
        arquivo_log,
        maxBytes=max_bytes,
        backupCount=backup_count,
        encoding="utf-8"
    )
    file_handler.setFormatter(fmt)
    file_handler.setLevel(nivel)
    logger.addHandler(file_handler)

    # Handler para console (apenas WARNING+ para não poluir)
    console_handler = logging.StreamHandler()
    console_handler.setFormatter(fmt)
    console_handler.setLevel(logging.WARNING)
    logger.addHandler(console_handler)

    logger.propagate = False
    return logger


def get_logger(nome: str) -> logging.Logger:
    """Obtém logger já configurado ou cria um novo com padrões."""
    logger = logging.getLogger(nome)
    if not logger.handlers:
        return configurar_logging(nome)
    return logger


# Loggers principais do projeto (criados sob demanda)
def logger_escritorio() -> logging.Logger:
    return get_logger("escritorio")


def logger_ciclo() -> logging.Logger:
    return get_logger("ciclo")


def logger_ciclo_alt() -> logging.Logger:
    return get_logger("ciclo_alt")


def logger_auditor() -> logging.Logger:
    return get_logger("auditor")


if __name__ == "__main__":
    # Teste rápido
    log = configurar_logging("teste")
    log.info("Logging configurado com rotação")
    log.warning("Aviso de teste")
    log.error("Erro de teste")
    print("Log salvo em: ~/projetos/escritorio/logs/teste.log")