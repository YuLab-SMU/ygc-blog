CONTENT_DIR ?= /home/wang/data/YGC-Notebooks/blogs

publish:
	npx quartz build -d $(CONTENT_DIR) -o docs ;\
	python cleanup_public_no_html.py ;\
	python correct-image-path.py ;\
	git add .;\
	git commit -m "update docs";\
	git push
