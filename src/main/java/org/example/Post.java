package org.example;

import org.eclipse.microprofile.openapi.annotations.media.Schema;

@Schema(description = "A blog post")
public class Post {

    @Schema(description = "Unique identifier of the post", example = "1")
    public Long id;

    @Schema(description = "ID of the user who created the post", example = "1")
    public Long userId;

    @Schema(description = "Title of the post", example = "My First Post")
    public String title;

    @Schema(description = "Body content of the post", example = "This is the post content...")
    public String body;

    public Post() {
    }

    public Post(Long userId, String title, String body) {
        this.userId = userId;
        this.title = title;
        this.body = body;
    }
}
