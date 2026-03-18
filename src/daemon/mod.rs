mod logging;

pub fn run() {
    logging::init();
    tracing::info!("Aegis daemon starting");
}
