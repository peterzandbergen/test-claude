package org.example;

import io.quarkus.test.junit.QuarkusTest;
import org.junit.jupiter.api.Test;

import static io.restassured.RestAssured.given;
import static org.hamcrest.CoreMatchers.is;
import static org.hamcrest.Matchers.greaterThan;

@QuarkusTest
class PostResourceTest {

    @Test
    void testGetAllPosts() {
        given()
            .when().get("/api/posts")
            .then()
            .statusCode(200)
            .body("size()", greaterThan(0));
    }

    @Test
    void testGetPostById() {
        given()
            .when().get("/api/posts/1")
            .then()
            .statusCode(200)
            .body("id", is(1));
    }
}
