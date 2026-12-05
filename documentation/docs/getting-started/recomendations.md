# Recommendations

* To understand testing better and to learn various techniques, read and search for articles about testing in other languages and products. Most practices and examples are universal and have nothing to do with what you test — only the tooling differs.
* Before adopting, once you have tried it and understood the need for tests, you should immediately think through and formalize:
 * The approach to organizing tests — what to test, what not to, how to name modules with tests, how to name helper modules. All this is needed to simplify working with tests in the future.
 * How to validate the "correctness" of tests so that they are really useful.

## Adoption

* If your company has many teams doing testing, you should:
 * Think through the update scheme; a release repository with updates via git is recommended.
 * It may be worth creating your own version of the engine based on the public version, in which you assemble testing "helpers" for your products.
