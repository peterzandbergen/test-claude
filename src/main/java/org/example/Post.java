package org.example;

public class Post {
    public Long id;
    public Long userId;
    public String title;
    public String body;

    public Post() {
    }

    public Post(Long userId, String title, String body) {
        this.userId = userId;
        this.title = title;
        this.body = body;
    }
}
