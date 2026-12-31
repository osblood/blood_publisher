# blood_publisher: the domain `http` is of the library webrpc, see scripts/oschema.sh
# The program is hpub. The service keeps the name blood_publisher.
NAME     = hpub
CONTRACT = blood_publisher
override OSCHEMA = scripts/oschema.sh

##@ blood_publisher
.PHONY: happ-check docs-check docs-build
happ-check: ## Check the screens against the service that runs here (first: make run)
	@scripts/happ_check.sh

docs-check: ## Check the manual chapter order
	@hdocs check docs/blood_publisher_manual

docs-build: ## Build the PDF and ebook manual
	@hdocs build docs/blood_publisher_manual --strict
